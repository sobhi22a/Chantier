using System.Text.RegularExpressions;
using Chantier.Core.Abstractions;
using Chantier.Core.DTOs.Materials;
using Chantier.Core.Entities.Materials;
using Chantier.Core.Exceptions;
using Chantier.Core.Validation;
using Chantier.Infrastructure.Imaging;

namespace Chantier.Infrastructure.Services;

/// <summary>
/// Envoi d'une photo en deux temps (ADR 0013), commun aux bons de livraison et aux justificatifs de depense (ADR 0025) : metadonnees controlees,
/// puis fichier JPEG verifie par ses octets magiques, limite en taille, compare a l'empreinte SHA-256 declaree, EXIF retire sans reencodage,
/// ecrit dans un espace temporaire puis deplace sous un nom aleatoire.
/// </summary>
internal static partial class JpegUpload
{
    [GeneratedRegex("^[0-9a-fA-F]{64}$")]
    private static partial Regex Sha256Pattern();

    /// <summary>400 par champ, puis 415 pour un autre type et 413 au-dela de la taille maximale.</summary>
    public static void CheckMetadata(CreatePhotoDto dto, long maxBytes)
    {
        var errors = new ErrorCollector();
        if (dto.ClientId is null || dto.ClientId == Guid.Empty)
        {
            errors.Add("clientId", "L'identifiant client est obligatoire.");
        }

        if (dto.TakenAt is null)
        {
            errors.Add("takenAt", "La date de prise de vue est obligatoire.");
        }

        if (dto.SizeBytes is null or <= 0)
        {
            errors.Add("sizeBytes", "La taille du fichier est obligatoire.");
        }

        if (dto.Sha256 is null || !Sha256Pattern().IsMatch(dto.Sha256))
        {
            errors.Add("sha256", "L'empreinte SHA-256 est obligatoire (64 caractères hexadécimaux).");
        }

        errors.ThrowIfAny();
        CheckContent(dto.ContentType, dto.SizeBytes, maxBytes);
    }

    /// <summary>Type JPEG (415) et taille annoncee (413), avant de lire le corps.</summary>
    public static void CheckContent(string? contentType, long? declaredLength, long maxBytes)
    {
        if (!string.Equals(contentType?.Split(';')[0].Trim(), Photo.JpegContentType, StringComparison.OrdinalIgnoreCase))
        {
            throw new UnsupportedFileTypeException();
        }

        if (declaredLength > maxBytes)
        {
            throw new FileTooLargeException();
        }
    }

    /// <summary>Un renvoi d'une photo deja recue : le contenu est lu en entier et compare a l'empreinte enregistree.</summary>
    public static async Task<bool> IsSameContentAsync(MeteredStream content, Photo photo, CancellationToken cancellationToken)
    {
        await content.DrainAsync(cancellationToken);
        return content.Sha256Hex() == photo.Sha256;
    }

    /// <summary>
    /// Ecrit le fichier (hors transaction de base) et renvoie sa cle et sa taille. L'appelant <b>supprime le fichier</b> si l'ecriture de la
    /// ligne echoue : jamais de fichier orphelin.
    /// </summary>
    public static async Task<(string Key, long StoredBytes)> StoreAsync(
        IPhotoStorage storage, MeteredStream content, Photo photo, DateTimeOffset now, CancellationToken cancellationToken)
    {
        await using var staged = await storage.StageAsync(cancellationToken);
        var storedBytes = await JpegMetadataStripper.StripAsync(content, staged.Stream, cancellationToken);
        if (content.Sha256Hex() != photo.Sha256)
        {
            throw new DomainRuleException(ErrorCodes.TypeFichierRefuse, "Le contenu ne correspond pas à l'empreinte déclarée.");
        }

        return (await storage.CommitAsync(staged, photo.SiteId, now, cancellationToken), storedBytes);
    }
}
