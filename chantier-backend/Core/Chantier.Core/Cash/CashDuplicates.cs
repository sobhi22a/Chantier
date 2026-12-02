using Chantier.Core.Entities.Cash;
using Chantier.Core.Materials;

namespace Chantier.Core.Cash;

/// <summary>Ce qui compare deux depenses pour reperer une double saisie.</summary>
public sealed record CashExpenseFingerprint(decimal Amount, DateOnly Date, Guid CategoryId, Guid? TierId, string? BeneficiaryName);

/// <summary>
/// Reperage des doubles saisies (US-CAI-002.7, US-CAI-003.9). Un <b>avertissement</b>, jamais un blocage. Les lignes annulees sont a ecarter par l'appelant.
/// </summary>
public static class CashDuplicates
{
    /// <summary>Meme montant, meme date, meme categorie, et meme beneficiaire quand les deux en ont un.</summary>
    public static bool IsPossibleDuplicate(CashExpenseFingerprint left, CashExpenseFingerprint right)
        => left.Amount == right.Amount
            && left.Date == right.Date
            && left.CategoryId == right.CategoryId
            && SameBeneficiary(left, right);

    /// <summary>
    /// Deux personnes choisies dans la liste se comparent par identifiant ; sinon les noms se comparent (sans casse ni accents).
    /// Un beneficiaire absent d'un cote ne distingue pas les deux saisies.
    /// </summary>
    public static bool SameBeneficiary(CashExpenseFingerprint left, CashExpenseFingerprint right)
    {
        if (left.TierId is { } leftTier && right.TierId is { } rightTier)
        {
            return leftTier == rightTier;
        }

        var leftName = NameNormalizer.Normalize(left.BeneficiaryName);
        var rightName = NameNormalizer.Normalize(right.BeneficiaryName);
        return leftName.Length == 0 || rightName.Length == 0 || leftName == rightName;
    }

    /// <summary>
    /// Alimentations « doublon possible » : une autre alimentation non annulee de la meme caisse a le meme montant et la meme date.
    /// </summary>
    public static IReadOnlySet<Guid> DuplicatedFundings(IEnumerable<(Guid Id, Guid CashBoxId, decimal Amount, DateOnly Date, CashTransferStatus Status)> fundings)
        => fundings
            .Where(funding => funding.Status != CashTransferStatus.Cancelled)
            .GroupBy(funding => (funding.CashBoxId, funding.Amount, funding.Date))
            .Where(group => group.Count() > 1)
            .SelectMany(group => group.Select(funding => funding.Id))
            .ToHashSet();
}
