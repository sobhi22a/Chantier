using Chantier.Core.Materials;
using Chantier.Core.Validation;

namespace Chantier.Core.Cash;

/// <summary>
/// Regles de saisie de la caisse (montants, dates, textes, motifs), pures : testables sans base. Les erreurs sont accumulees par champ
/// (400 <c>VALIDATION</c>, ou <c>DATE_INVALIDE</c> pour une date).
/// </summary>
public static class CashRules
{
    public const int NoteMaxLength = 200;
    public const int BeneficiaryMaxLength = 100;
    public const int ReferenceMaxLength = 50;
    public const int ReasonCodeMaxLength = 50;

    /// <summary>
    /// Garde technique : plus grand montant d'une ligne. Les sommes de milliers de lignes tiennent ainsi dans les colonnes <c>decimal(18,2)</c>
    /// (un refus clair, jamais une erreur du serveur).
    /// </summary>
    public const decimal MaxAmount = 999_999_999_999.99m;

    /// <summary>Motif d'une contestation qui exige le montant reellement recu.</summary>
    public const string WrongAmountReason = "WrongAmount";

    /// <summary>Motif d'annulation d'une depense mise sur une autre caisse.</summary>
    public const string WrongBoxReason = "WrongBox";

    /// <summary>Montant en DZD : obligatoire, strictement positif, 2 decimales au plus. <b>Jamais d'arrondi</b> d'un montant saisi (H-CAI-10).</summary>
    public static decimal CheckAmount(decimal? value, string field, ErrorCollector errors)
    {
        if (value is not { } amount)
        {
            errors.Add(field, "Le montant est obligatoire.");
            return 0m;
        }

        if (amount <= 0m)
        {
            errors.Add(field, "Le montant doit être supérieur à zéro.");
        }
        else
        {
            CheckScaleAndSize(amount, field, errors);
        }

        return amount;
    }

    /// <summary>Seuil « solde bas » : facultatif, zero ou plus, 2 decimales au plus.</summary>
    public static decimal? CheckThreshold(decimal? value, string field, ErrorCollector errors)
    {
        if (value is < 0m)
        {
            errors.Add(field, "Le seuil ne peut pas être négatif.");
        }
        else if (value is { } threshold)
        {
            CheckScaleAndSize(threshold, field, errors);
        }

        return value;
    }

    /// <summary>Date metier complete, jamais apres le jour d'Algerie ; aucune limite dans le passe.</summary>
    public static DateOnly CheckDate(DateOnly? value, DateOnly today, string field, ErrorCollector errors)
    {
        if (value is not { } date)
        {
            errors.AddInvalidDate(field, "La date est obligatoire.");
            return today;
        }

        if (date > today)
        {
            errors.AddInvalidDate(field, "La date ne peut pas être dans le futur.");
        }

        return date;
    }

    /// <summary>Texte facultatif nettoye (<c>null</c> si vide), longueur limitee.</summary>
    public static string? CheckText(string? value, int maxLength, string field, ErrorCollector errors)
    {
        var text = string.IsNullOrWhiteSpace(value) ? null : value.Trim();
        if (text?.Length > maxLength)
        {
            errors.Add(field, $"Trop long ({maxLength} caractères au maximum).");
        }

        return text;
    }

    /// <summary>Texte obligatoire (motif libre d'une annulation).</summary>
    public static string CheckRequiredText(string? value, int maxLength, string field, ErrorCollector errors)
    {
        var text = CheckText(value, maxLength, field, errors);
        if (text is null)
        {
            errors.Add(field, "Le motif est obligatoire.");
        }

        return text ?? string.Empty;
    }

    /// <summary>Motif obligatoire pris dans la liste ; « Other » impose la remarque <paramref name="note"/> (champ <paramref name="noteField"/>).</summary>
    public static string CheckReason(string? code, IReadOnlyList<string> allowed, string? note, string field, string noteField, ErrorCollector errors)
    {
        if (string.IsNullOrWhiteSpace(code))
        {
            errors.Add(field, "Le motif est obligatoire.");
            return string.Empty;
        }

        if (!allowed.Contains(code, StringComparer.Ordinal))
        {
            errors.Add(field, "Ce motif n'existe pas pour cette action.");
        }
        else if (code == ReasonRules.Other && note is null)
        {
            errors.Add(noteField, "Une remarque est obligatoire pour le motif « Autre ».");
        }

        return code;
    }

    private static void CheckScaleAndSize(decimal amount, string field, ErrorCollector errors)
    {
        if (amount != decimal.Round(amount, Money.Decimals))
        {
            errors.Add(field, "Deux décimales au maximum.");
        }
        else if (amount > MaxAmount)
        {
            errors.Add(field, "Ce montant est trop grand : vérifiez la saisie (en dinars, pas en centimes).");
        }
    }
}
