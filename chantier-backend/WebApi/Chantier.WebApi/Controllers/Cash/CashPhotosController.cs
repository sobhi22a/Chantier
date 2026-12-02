using Chantier.Core.Cash;
using Chantier.Core.Identity;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Models.Materials;
using Chantier.WebApi.Options;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Cash;

/// <summary>
/// Photos de justificatif d'une dépense, en deux temps (métadonnées puis fichier JPEG). Routes et droits distincts des photos de bon : seuls le titulaire
/// et ceux qui voient la caisse les lisent, les autres reçoivent 404.
/// </summary>
[ApiController]
[Route("api/v1")]
[Produces("application/json")]
public sealed class CashPhotosController(ICashPhotoService photos) : ControllerBase
{
    /// <summary>
    /// Créer les métadonnées d'un justificatif (5 au plus par dépense : 422 <c>PHOTOS_TROP_NOMBREUSES</c>), sur une dépense Saisie, À compléter ou
    /// Approuvée. Un même <c>clientId</c> renvoyé donne 200 et les mêmes métadonnées.
    /// </summary>
    [HttpPost("cash-boxes/{boxId:guid}/expenses/{expenseId:guid}/photos")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Use)]
    [ProducesResponseType<CashPhotoResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<CashPhotoResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status413PayloadTooLarge, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status415UnsupportedMediaType, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashPhotoResponse>> Create(
        Guid boxId, Guid expenseId, [FromBody] CreatePhotoRequest request, CancellationToken cancellationToken)
    {
        var result = await photos.CreateAsync(boxId, expenseId, request.ToDto(), cancellationToken: cancellationToken);
        return result.Created
            ? CreatedAtAction(nameof(Download), new { photoId = result.Photo.Id }, result.Photo)
            : Ok(result.Photo);
    }

    /// <summary>
    /// Retirer un justificatif d'une dépense Saisie ou À compléter. La dernière photo d'une dépense sans motif ne se retire pas (422
    /// <c>JUSTIFICATIF_OU_MOTIF_OBLIGATOIRE</c>). Déjà retiré : 204.
    /// </summary>
    [HttpDelete("cash-boxes/{boxId:guid}/expenses/{expenseId:guid}/photos/{photoId:guid}")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Use)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<IActionResult> Delete(Guid boxId, Guid expenseId, Guid photoId, CancellationToken cancellationToken)
    {
        await photos.RemoveAsync(boxId, expenseId, photoId, cancellationToken: cancellationToken);
        return NoContent();
    }

    /// <summary>
    /// Envoyer le fichier : le corps est l'image JPEG elle-même (<c>Content-Type: image/jpeg</c>, 5 Mo au plus). Mêmes contrôles que les photos de bon :
    /// octets magiques, empreinte SHA-256, EXIF retiré. Même contenu renvoyé : 200 ; autre contenu : 409 <c>PHOTO_DEJA_ENVOYEE</c> ; 413
    /// <c>FICHIER_TROP_GROS</c> ; 415 <c>TYPE_FICHIER_REFUSE</c>. Accepté même si la caisse a été clôturée après la déclaration.
    /// </summary>
    [HttpPut("cash-photos/{photoId:guid}/content")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.Use)]
    [RequestSizeLimit(RequestLimits.PhotoMaxBodyBytes)]
    [ProducesResponseType<CashPhotoResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status409Conflict, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status413PayloadTooLarge, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status415UnsupportedMediaType, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<CashPhotoResponse>> Upload(Guid photoId, CancellationToken cancellationToken)
        => Ok(await photos.UploadAsync(photoId, Request.Body, Request.ContentType, Request.ContentLength, cancellationToken: cancellationToken));

    /// <summary>
    /// Lire le fichier (<c>image/jpeg</c>, <c>nosniff</c>, <c>Cache-Control: private, no-cache</c> avec un <c>ETag</c>). Introuvable pour qui ne voit pas la
    /// caisse, ou si le fichier n'est pas arrivé.
    /// </summary>
    [HttpGet("cash-photos/{photoId:guid}/content")]
    [HasPermission(PermissionResources.CashBoxes, PermissionActions.View)]
    [Produces("image/jpeg", "application/problem+json")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status304NotModified)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<IActionResult> Download(Guid photoId, CancellationToken cancellationToken)
    {
        var content = await photos.OpenAsync(photoId, cancellationToken);
        Response.Headers.XContentTypeOptions = "nosniff";

        // Revalidation a chaque lecture (poste partage, droit retire) : 304 apres controle du droit, sans retelechargement.
        Response.Headers.CacheControl = "private, no-cache";
        var etag = new Microsoft.Net.Http.Headers.EntityTagHeaderValue($"\"photo-{photoId:N}\"");
        return File(content.Content, content.ContentType, lastModified: null, entityTag: etag);
    }
}
