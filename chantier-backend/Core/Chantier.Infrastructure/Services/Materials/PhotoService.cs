using Ardalis.Specification;
using Chantier.Core.Abstractions;
using Chantier.Core.DTOs.Materials;
using Chantier.Core.Entities.Materials;
using Chantier.Core.Entities.Sites;
using Chantier.Core.Exceptions;
using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.Core.Specifications.Materials;
using Chantier.Infrastructure.Imaging;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

namespace Chantier.Infrastructure.Services.Materials;

/// <summary>
/// Photos des bons de livraison (ADR 0013). Deux temps : les metadonnees (idempotentes par <c>clientId</c>, creables hors ligne, 5 par livraison au plus), puis le fichier
/// JPEG, un a la fois : octets magiques, taille limitee, empreinte SHA-256 comparee a celle declaree, metadonnees EXIF retirees sans reencodage, ecriture dans un fichier
/// temporaire puis deplacement sous un nom aleatoire. Un envoi identique est sans effet (200), un contenu different sur une photo deja envoyee est refuse (409).
/// La lecture exige <c>DeliveryPhotos.View</c> : sans elle, ou pour un autre chantier, la photo est introuvable (404 indiscernable).
/// </summary>
public sealed class PhotoService(
    ApplicationDbContext db,
    IRepositoryBase<Photo> photos,
    IRepositoryBase<Delivery> deliveries,
    IRepositoryBase<Site> sites,
    IPhotoStorage storage,
    IRequestEventWriter events,
    IUserPermissions permissions,
    IOptions<MaterialsOptions> options,
    IOptions<PhotoStorageOptions> storageOptions,
    TimeProvider time) : IPhotoService
{
    private long MaxBytes => storageOptions.Value.MaxPhotoBytes;

    public async Task<PhotoCreationResult> CreateAsync(Guid siteId, Guid deliveryId, CreatePhotoDto dto, RequestActionContext? context = null, CancellationToken cancellationToken = default)
    {
        await RequireAsync(Permissions.DeliveryPhotosCreate, cancellationToken);

        JpegUpload.CheckMetadata(dto, MaxBytes);

        var clientId = dto.ClientId!.Value;

        // Renvoi du meme clientId : memes metadonnees, aucun effet (meme si la livraison a ete annulee depuis).
        if (await FindByClientIdAsync(siteId, clientId, cancellationToken) is { } existing)
        {
            return Existing(existing, deliveryId);
        }

        await EnsureSiteWritableAsync(siteId, cancellationToken);

        try
        {
            var created = await DbTransactions.RunAsync(db, async () =>
            {
                await AppLocks.AcquireAsync(db, MaterialLocks.Delivery(deliveryId), cancellationToken);
                return await MaterialLocks.RetryAsync(db, async () =>
                {
                    if (await FindByClientIdAsync(siteId, clientId, cancellationToken) is { } known)
                    {
                        return (Photo: known, Created: false);
                    }

                    var delivery = await deliveries.FirstOrDefaultAsync(new DeliveryBySiteAndIdSpecification(siteId, deliveryId), cancellationToken)
                        ?? throw new NotFoundException();
                    if (delivery.IsCancelled)
                    {
                        throw new DomainRuleException(ErrorCodes.TransitionInterdite, "Une livraison annulée ne reçoit plus de photo.");
                    }

                    // R2-05 : les places sont les photos recues et les envois recents encore en attente ; une metadonnee dont le fichier n'est jamais arrive
                    // libere sa place apres PendingPhotoHoldHours (elle ne bloque plus la livraison a vie).
                    var holdSince = time.GetUtcNow().AddHours(-options.Value.PendingPhotoHoldHours);
                    var taken = await db.Photos.CountAsync(
                        photo => photo.DeliveryId == deliveryId && (photo.ContentStatus == PhotoContentStatus.Uploaded || photo.CreatedAt > holdSince), cancellationToken);
                    if (taken >= options.Value.MaxPhotosPerDelivery)
                    {
                        throw new DomainRuleException(ErrorCodes.PhotosTropNombreuses, "Le nombre maximal de photos pour cette livraison est atteint.");
                    }

                    var photo = Photo.Create(siteId, deliveryId, clientId, dto.ClientCreatedAt, dto.TakenAt!.Value, dto.SizeBytes!.Value, dto.Sha256!.ToLowerInvariant());
                    db.Photos.Add(photo);
                    await db.SaveChangesAsync(cancellationToken);
                    return (Photo: photo, Created: true);
                });
            }, cancellationToken);

            return created.Created ? new PhotoCreationResult(PhotoResponse.From(created.Photo), true) : Existing(created.Photo, deliveryId);
        }
        catch (DbUpdateException exception) when (exception.IsUniqueViolation())
        {
            // Deux envois du meme clientId en parallele : l'index unique tranche.
            db.ChangeTracker.Clear();
            if (await FindByClientIdAsync(siteId, clientId, cancellationToken) is { } winner)
            {
                return Existing(winner, deliveryId);
            }

            throw;
        }
    }

    public async Task<PhotoUploadResult> UploadAsync(Guid siteId, Guid photoId, Stream content, string? contentType, long? declaredLength, CancellationToken cancellationToken = default)
    {
        await RequireAsync(Permissions.DeliveryPhotosCreate, cancellationToken);

        JpegUpload.CheckContent(contentType, declaredLength, MaxBytes);

        var photo = await LoadAsync(siteId, photoId, cancellationToken);
        var linkedDeliveryId = photo.DeliveryId!.Value;
        await using var metered = new MeteredStream(content, MaxBytes);

        // Deja envoyee : le meme contenu est un renvoi (200 sans effet), un autre contenu est refuse.
        if (photo.IsUploaded)
        {
            return await JpegUpload.IsSameContentAsync(metered, photo, cancellationToken)
                ? new PhotoUploadResult(PhotoResponse.From(photo), Stored: false)
                : throw new ConflictException(PhotoResponse.From(photo), ErrorCodes.PhotoDejaEnvoyee);
        }

        await EnsureSiteWritableAsync(siteId, cancellationToken);

        var (key, storedBytes) = await JpegUpload.StoreAsync(storage, metered, photo, time.GetUtcNow(), cancellationToken);

        try
        {
            return await DbTransactions.RunAsync(db, async () =>
            {

                // Ordre des verrous (MaterialLocks) : la livraison (dont la photo recue met a jour le compteur), puis la photo.
                await AppLocks.AcquireAsync(db, MaterialLocks.Delivery(linkedDeliveryId), cancellationToken);
                await AppLocks.AcquireAsync(db, MaterialLocks.Photo(photoId), cancellationToken);
                return await MaterialLocks.RetryAsync(db, async () =>
                {
                    // R2-04 : la photo lue plus haut est deja suivie par le contexte ; la relire sans vider le suivi rendrait l'etat perime (« en attente ») et
                    // l'ecriture perdrait sur le rowversion (409 pour un fichier pourtant recu). Apres le verrou, on repart d'une lecture neuve.
                    db.ChangeTracker.Clear();
                    var current = await LoadAsync(siteId, photoId, cancellationToken);

                    // Un autre envoi du meme fichier a gagne la course : le notre est sans effet (meme empreinte declaree par construction).
                    if (current.IsUploaded)
                    {
                        await storage.DeleteAsync(key, cancellationToken);
                        return new PhotoUploadResult(PhotoResponse.From(current), Stored: false);
                    }

                    current.MarkUploaded(key, storedBytes, time.GetUtcNow());

                    // La photo n'existe pour de bon qu'ici (R2-05) : le compteur de la livraison (« BL manquant ») et l'historique n'avancent qu'avec le fichier.
                    var delivery = await deliveries.FirstOrDefaultAsync(new DeliveryBySiteAndIdSpecification(siteId, linkedDeliveryId), cancellationToken)
                        ?? throw new NotFoundException();
                    delivery.AddPhoto();
                    events.Add(delivery, MaterialEventType.PhotoAdded, RequestActionContext.Api);
                    await db.SaveChangesAsync(cancellationToken);
                    return new PhotoUploadResult(PhotoResponse.From(current), Stored: true);
                });
            }, cancellationToken);
        }
        catch
        {
            // Jamais de fichier orphelin si l'ecriture de la ligne echoue.
            await storage.DeleteAsync(key, CancellationToken.None);
            throw;
        }
    }

    public async Task<PhotoContent> OpenAsync(Guid siteId, Guid photoId, CancellationToken cancellationToken = default)
    {
        // Sans la permission : meme reponse qu'une photo inexistante ou d'un autre chantier.
        if (!await permissions.HasAsync(Permissions.DeliveryPhotosView, cancellationToken))
        {
            throw new NotFoundException();
        }

        var photo = await LoadAsync(siteId, photoId, cancellationToken);
        if (photo.StorageKey is not { } key || storage.OpenRead(key) is not { } stream)
        {
            throw new NotFoundException();
        }

        return new PhotoContent(stream, photo.ContentType, stream.Length);
    }

    // --- Outils ---

    private static PhotoCreationResult Existing(Photo existing, Guid deliveryId)
    {
        // Le meme clientId pour une autre livraison (ou pour un justificatif de caisse) est une erreur de saisie : jamais la photo d'un autre sujet.
        if (existing.DeliveryId != deliveryId)
        {
            throw new Core.Exceptions.ValidationException("clientId", "Cet identifiant client est déjà utilisé.");
        }

        return new PhotoCreationResult(PhotoResponse.From(existing), Created: false);
    }

    private async Task<Photo> LoadAsync(Guid siteId, Guid photoId, CancellationToken cancellationToken)
        => await photos.FirstOrDefaultAsync(new PhotoBySiteAndIdSpecification(siteId, photoId), cancellationToken) ?? throw new NotFoundException();

    private async Task<Photo?> FindByClientIdAsync(Guid siteId, Guid clientId, CancellationToken cancellationToken)
        => await photos.FirstOrDefaultAsync(new PhotoByClientIdSpecification(siteId, clientId), cancellationToken);

    private async Task EnsureSiteWritableAsync(Guid siteId, CancellationToken cancellationToken)
    {
        var site = await sites.GetByIdAsync(siteId, cancellationToken) ?? throw new NotFoundException();
        site.EnsureWritable();
    }

    private async Task RequireAsync(string permission, CancellationToken cancellationToken)
    {
        if (!await permissions.HasAsync(permission, cancellationToken))
        {
            throw new ForbiddenException();
        }
    }
}
