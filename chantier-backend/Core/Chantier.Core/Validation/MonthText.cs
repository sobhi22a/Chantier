using System.Globalization;
using Chantier.Core.Exceptions;

namespace Chantier.Core.Validation;

/// <summary>Un mois du contrat d'API : <c>AAAA-MM</c> strict.</summary>
public static class MonthText
{
    /// <returns>Premier et dernier jour du mois.</returns>
    public static (DateOnly From, DateOnly To) Parse(string? month)
    {
        if (!DateOnly.TryParseExact(month?.Trim() + "-01", "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out var first)
            || first.Year is < 2000 or > 9000)
        {
            throw new Exceptions.ValidationException("month", "Le mois s'écrit AAAA-MM.", ErrorCodes.DateInvalide);
        }

        return (first, first.AddMonths(1).AddDays(-1));
    }

    public static string Of(DateOnly date) => date.ToString("yyyy-MM", CultureInfo.InvariantCulture);
}
