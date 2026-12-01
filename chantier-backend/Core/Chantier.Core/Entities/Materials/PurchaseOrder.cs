using Chantier.Core.Entities.Common;

namespace Chantier.Core.Entities.Materials;

/// <summary>
/// Bon de commande (BC-001...) : les demandes commandees ensemble chez un fournisseur, une <see cref="MaterialOrder"/> par demande (ADR 0018).
/// Le numero est attribue par le serveur au moment de « Commander », unique par chantier et jamais reutilise. <b>Ce n'est pas une donnee commerciale</b> :
/// qui voit la demande voit son numero de bon. Prix, montants et reference externe restent sur chaque ligne (<c>Prices.View</c>, ADR 0012).
/// </summary>
public class PurchaseOrder : BasicEntity, ISiteScoped
{
    public const int NumberMaxLength = 20;

    // EF Core
    private PurchaseOrder()
    {
    }

    public Guid SiteId { get; private set; }

    /// <summary>Numero <c>BC-nnn</c>, dans la transaction qui ecrit le bon.</summary>
    public string Number { get; private set; } = string.Empty;

    /// <summary>Idempotence de la commande groupee (un renvoi rend le meme bon) ; absent pour la commande d'une seule demande, idempotente par sa ligne.</summary>
    public Guid? ClientId { get; private set; }

    public Guid SupplierId { get; private set; }

    public DateOnly OrderDate { get; private set; }

    public static PurchaseOrder Create(Guid siteId, string number, Guid? clientId, Guid supplierId, DateOnly orderDate)
        => new() { SiteId = siteId, Number = number, ClientId = clientId, SupplierId = supplierId, OrderDate = orderDate };

    /// <summary>Reserve a un bon d'une seule ligne : l'appelant le verifie (un bon n'a qu'un fournisseur).</summary>
    public void ChangeSupplier(Guid supplierId) => SupplierId = supplierId;
}
