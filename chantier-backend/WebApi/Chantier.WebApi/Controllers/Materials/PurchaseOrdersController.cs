using System.ComponentModel.DataAnnotations;
using Chantier.Core.Identity;
using Chantier.Core.Materials;
using Chantier.WebApi.Authorization;
using Chantier.WebApi.Filters;
using Chantier.WebApi.Models.Materials;
using Microsoft.AspNetCore.Mvc;

namespace Chantier.WebApi.Controllers.Materials;

/// <summary>
/// Bons de commande d'un chantier (BC-nnn) : plusieurs demandes validées chez un même fournisseur. Création réservée aux Achats et à l'Admin ;
/// lecture ouverte à qui voit les demandes du chantier.
/// La modification et l'annulation se font demande par demande (<c>/requests/{requestId}/order</c>). Un chantier non affecté est introuvable (404).
/// </summary>
[ApiController]
[SiteScoped]
[Route("api/v1/sites/{siteId:guid}/purchase-orders")]
[Produces("application/json")]
public sealed class PurchaseOrdersController(IOrderService orders) : ControllerBase
{
    /// <summary>
    /// Commander plusieurs demandes validées sous un seul bon. Le numéro <c>BC-nnn</c> est attribué par le serveur, unique dans le chantier.
    /// Tout ou rien : si une demande ne peut pas être commandée, 422 et <c>errors</c> liste chaque demande refusée avec son code.
    /// Un même <c>clientId</c> renvoyé donne 200 et le même bon.
    /// </summary>
    [HttpPost]
    [HasPermission(PermissionResources.Orders, PermissionActions.Create)]
    [ProducesResponseType<PurchaseOrderResponse>(StatusCodes.Status201Created)]
    [ProducesResponseType<PurchaseOrderResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status422UnprocessableEntity, "application/problem+json")]
    public async Task<ActionResult<PurchaseOrderResponse>> Create(Guid siteId, [FromBody] CreatePurchaseOrderRequest request, CancellationToken cancellationToken)
    {
        var result = await orders.CreatePurchaseOrderAsync(siteId, request.ToDto(), cancellationToken);
        return StatusCode(result.Created ? StatusCodes.Status201Created : StatusCodes.Status200OK, result.Order);
    }

    /// <summary>
    /// Bon de commande complet : fournisseur, chantier et demandes commandées, pour l'imprimer ou saisir les livraisons. Le téléphone du fournisseur
    /// et les prix suivent les droits <c>SupplierPhone.View</c> et <c>Prices.View</c>.
    /// </summary>
    [HttpGet("{purchaseOrderId:guid}")]
    [HasPermission(PermissionResources.Requests, PermissionActions.View)]
    [ProducesResponseType<PurchaseOrderDetailResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status404NotFound, "application/problem+json")]
    public async Task<ActionResult<PurchaseOrderDetailResponse>> Get(Guid siteId, Guid purchaseOrderId, CancellationToken cancellationToken)
        => Ok(await orders.GetPurchaseOrderAsync(siteId, purchaseOrderId, cancellationToken));
}

/// <summary>Aides à la commande, sur tous les chantiers visibles de l'utilisateur.</summary>
[ApiController]
[Route("api/v1/order-suggestions")]
[Produces("application/json")]
public sealed class OrderSuggestionsController(IOrderService orders) : ControllerBase
{
    /// <summary>
    /// Aperçu d'une commande : prix de la fiche (ou prix saisi), montant de chaque demande et total, calculés par le serveur ; motif des demandes
    /// qui ne peuvent pas être commandées. Rien n'est écrit : le POST sert seulement à porter les prix saisis. Les montants suivent <c>Prices.View</c>.
    /// </summary>
    [HttpPost("prices")]
    [HasPermission(PermissionResources.Orders, PermissionActions.Create)]
    [ProducesResponseType<OrderPreviewResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden, "application/problem+json")]
    public async Task<ActionResult<OrderPreviewResponse>> Prices([FromBody] OrderPreviewRequest request, CancellationToken cancellationToken)
        => Ok(await orders.PreviewAsync(request.ToDto(), cancellationToken));

    /// <summary>Dernier fournisseur actif chez qui chaque produit a été commandé ; un produit jamais commandé n'apparaît pas. Aucun prix.</summary>
    /// <param name="productId">Produits du catalogue (50 au plus), paramètre répété.</param>
    [HttpGet("suppliers")]
    [HasPermission(PermissionResources.Orders, PermissionActions.Create)]
    [ProducesResponseType<IReadOnlyList<LastSupplierResponse>>(StatusCodes.Status200OK)]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status400BadRequest, "application/problem+json")]
    [ProducesResponseType<ProblemDetails>(StatusCodes.Status403Forbidden, "application/problem+json")]
    public async Task<ActionResult<IReadOnlyList<LastSupplierResponse>>> LastSuppliers(
        [FromQuery, MaxLength(50, ErrorMessage = "50 produits au plus.")] Guid[] productId,
        CancellationToken cancellationToken)
        => Ok(await orders.LastSuppliersAsync(productId, cancellationToken));
}
