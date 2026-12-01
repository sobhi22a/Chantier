using System.Globalization;
using Chantier.Core.Entities.Common;

namespace Chantier.Core.Entities.Materials;

/// <summary>
/// En-tete d'une demande de materiaux (ADR 0019) : le numero <c>DEM-nnn</c> partage par ses lignes (<see cref="MaterialRequest"/>), une remarque generale,
/// l'auteur et la date. Zone, date de besoin, urgence et statut restent sur chaque ligne. Il ne se modifie plus apres sa creation.
/// </summary>
public class RequestGroup : BasicEntity, ISiteScoped
{
    public const int NumberMaxLength = 20;

    public const int NoteMaxLength = 200;

    /// <summary>Lignes au plus par demande.</summary>
    public const int MaxLines = 30;

    // EF Core
    private RequestGroup()
    {
    }

    public Guid SiteId { get; private set; }

    /// <summary>Numero <c>DEM-nnn</c>, attribue par le serveur dans la transaction de la creation.</summary>
    public string Number { get; private set; } = string.Empty;

    /// <summary>Idempotence de la creation groupee et rattachement des lignes saisies hors ligne ; absent pour une ligne creee seule.</summary>
    public Guid? ClientId { get; private set; }

    public string? Note { get; private set; }

    public static RequestGroup Create(Guid siteId, string number, Guid? clientId, string? note)
        => new() { SiteId = siteId, Number = number, ClientId = clientId, Note = note };

    /// <summary>
    /// Numero affiche d'une ligne : la premiere porte le numero de la demande, les suivantes ajoutent leur rang sur deux chiffres
    /// (<c>DEM-014/02</c> : le tri par numero garde l'ordre des lignes).
    /// </summary>
    public string LineNumberLabel(int lineNumber)
    {
        ArgumentOutOfRangeException.ThrowIfLessThan(lineNumber, 1);
        return lineNumber == 1 ? Number : string.Create(CultureInfo.InvariantCulture, $"{Number}/{lineNumber:00}");
    }
}
