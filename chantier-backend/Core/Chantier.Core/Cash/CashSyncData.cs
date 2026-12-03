using System.Globalization;
using Chantier.Core.DTOs.Cash;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Sync;

namespace Chantier.Core.Cash;

/// <summary>
/// Forme reduite d'une caisse pour la direction (ADR 0026, contrat §7) : <b>aucun montant</b>. Reçue pour toutes les caisses <b>ouvertes</b>,
/// sans filtre d'affectation (la direction gère des chantiers où elle n'est pas affectée) ; une pierre tombale est envoyée à la clôture.
/// </summary>
public sealed record CashBoxOverviewSyncData(
    Guid Id,
    string Number,
    Guid SiteId,
    string SiteCode,
    string SiteName,
    string? SiteNameAr,
    Guid HolderUserId,
    string HolderName,
    CashBoxStatus Status,
    string Version);

/// <summary>Personne affectee a un chantier, telle que recue par le titulaire d'une caisse (nom et metiers, jamais telephone ni tarif).</summary>
public sealed record SyncTradeRef(string NameFr, string? NameAr);

/// <summary><c>Id</c> = identifiant de l'affectation (<c>SiteTier.Id</c>) : c'est lui qui porte la pierre tombale d'un retrait.</summary>
public sealed record SyncSitePersonData(Guid Id, Guid SiteId, Guid TierId, string FullName, IReadOnlyList<SyncTradeRef> Trades, bool IsActive);

/// <summary>Enveloppe des resultats de push de la caisse (ADR 0026) : formes de synchronisation, jamais la forme REST complete.</summary>
public sealed record CashSyncResource(
    CashExpenseResponse? Expense,
    CashExpenseResponse? PreviousExpense,
    CashTransferResponse? Transfer,
    IReadOnlyList<object> CashBoxes);

/// <summary>Noms canoniques des champs corrigeables d'une depense (ADR 0011, contrat §7).</summary>
public static class CashExpenseFieldNames
{
    public const string Amount = "amount";
    public const string Date = "date";
    public const string CategoryId = "categoryId";
    public const string TierId = "tierId";
    public const string BeneficiaryName = "beneficiaryName";
    public const string Note = "note";
    public const string NoProofReasonCode = "noProofReasonCode";
}

/// <summary>
/// Correction partielle d'une depense envoyee hors ligne : seuls les champs presents sont compares et appliques (les autres gardent la
/// valeur du serveur). Un champ nullable efface explicitement se distingue d'un champ non touche par son drapeau <c>Clear*</c>.
/// </summary>
public sealed record CashExpenseChanges(
    decimal? Amount,
    DateOnly? Date,
    Guid? CategoryId,
    Guid? TierId,
    bool ClearTier,
    string? BeneficiaryName,
    bool ClearBeneficiary,
    string? Note,
    bool ClearNote,
    string? NoProofReasonCode,
    bool ClearNoProofReason,
    bool? WithPhoto)
{
    /// <summary>Champs non touches repris de la depense actuelle ; a n'appeler qu'apres un merge sans conflit (ADR 0011).</summary>
    public CashExpenseFields ApplyTo(CashExpense current) => new(
        Amount ?? current.Amount,
        Date ?? current.Date,
        CategoryId ?? current.CategoryId,
        ClearTier ? null : TierId ?? current.TierId,
        ClearBeneficiary ? null : BeneficiaryName ?? current.BeneficiaryName,
        ClearNote ? null : Note ?? current.Note,
        ClearNoProofReason ? null : NoProofReasonCode ?? current.NoProofReasonCode,
        WithPhoto ?? current.PhotoCount + current.PendingPhotoCount > 0);
}

/// <summary>
/// Formes canoniques (chaines) des champs corrigeables d'une depense, pour la comparaison a trois valeurs d'une correction hors ligne
/// (ADR 0011), sur le modele de <see cref="Chantier.Core.Materials.DeliveryCanonical"/>.
/// </summary>
public static class CashExpenseCanonical
{
    /// <summary>Etat actuel complet de la depense.</summary>
    public static IReadOnlyDictionary<string, string?> Of(CashExpense expense) => new Dictionary<string, string?>(StringComparer.Ordinal)
    {
        [CashExpenseFieldNames.Amount] = Amount(expense.Amount),
        [CashExpenseFieldNames.Date] = Date(expense.Date),
        [CashExpenseFieldNames.CategoryId] = expense.CategoryId.ToString(),
        [CashExpenseFieldNames.TierId] = expense.TierId?.ToString(),
        [CashExpenseFieldNames.BeneficiaryName] = Text(expense.BeneficiaryName),
        [CashExpenseFieldNames.Note] = Text(expense.Note),
        [CashExpenseFieldNames.NoProofReasonCode] = Text(expense.NoProofReasonCode),
    };

    /// <summary>Seulement les champs presents dans la correction (valeurs proposees, ou valeurs de depart du telephone).</summary>
    public static IReadOnlyDictionary<string, string?> Of(CashExpenseChanges changes)
    {
        var values = new Dictionary<string, string?>(StringComparer.Ordinal);

        if (changes.Amount is { } amount)
        {
            values[CashExpenseFieldNames.Amount] = Amount(amount);
        }

        if (changes.Date is { } date)
        {
            values[CashExpenseFieldNames.Date] = Date(date);
        }

        if (changes.CategoryId is { } categoryId)
        {
            values[CashExpenseFieldNames.CategoryId] = categoryId.ToString();
        }

        if (changes.TierId is { } tierId)
        {
            values[CashExpenseFieldNames.TierId] = tierId.ToString();
        }
        else if (changes.ClearTier)
        {
            values[CashExpenseFieldNames.TierId] = null;
        }

        if (changes.BeneficiaryName is { } beneficiary)
        {
            values[CashExpenseFieldNames.BeneficiaryName] = Text(beneficiary);
        }
        else if (changes.ClearBeneficiary)
        {
            values[CashExpenseFieldNames.BeneficiaryName] = null;
        }

        if (changes.Note is { } note)
        {
            values[CashExpenseFieldNames.Note] = Text(note);
        }
        else if (changes.ClearNote)
        {
            values[CashExpenseFieldNames.Note] = null;
        }

        if (changes.NoProofReasonCode is { } reason)
        {
            values[CashExpenseFieldNames.NoProofReasonCode] = Text(reason);
        }
        else if (changes.ClearNoProofReason)
        {
            values[CashExpenseFieldNames.NoProofReasonCode] = null;
        }

        return values;
    }

    private static string Amount(decimal value) => value.ToString("0.00", CultureInfo.InvariantCulture);

    private static string Date(DateOnly date) => date.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);

    private static string? Text(string? value) => string.IsNullOrWhiteSpace(value) ? null : value.Trim();
}
