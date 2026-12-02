using Chantier.Core.Cash;
using Chantier.Core.DTOs.Cash;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Validation;

namespace Chantier.Infrastructure.Services.Cash;

/// <summary>Controle de saisie d'une remise d'argent, commun a l'ouverture et aux alimentations.</summary>
internal static class CashTransferInput
{
    public static ValidatedCashTransfer Validate(CashTransferFields fields, DateOnly today, ErrorCollector errors)
    {
        var amount = CashRules.CheckAmount(fields.Amount, "amount", errors);
        var date = CashRules.CheckDate(fields.Date, today, "date", errors);
        if (fields.PaymentMode is null)
        {
            errors.Add("paymentMode", "Le mode de remise est obligatoire.");
        }

        var reference = CashRules.CheckText(fields.Reference, CashRules.ReferenceMaxLength, "reference", errors);
        var note = CashRules.CheckText(fields.Note, CashRules.NoteMaxLength, "note", errors);
        return new ValidatedCashTransfer(amount, date, fields.PaymentMode ?? PaymentMode.Cash, reference, note);
    }

    /// <summary>Identifiant d'idempotence obligatoire pour toute creation.</summary>
    public static Guid CheckClientId(Guid? clientId, ErrorCollector errors)
    {
        if (clientId is null || clientId == Guid.Empty)
        {
            errors.Add("clientId", "L'identifiant client est obligatoire.");
        }

        return clientId ?? Guid.Empty;
    }

    /// <summary>Le meme identifiant pour une autre caisse est une erreur de saisie, jamais la ligne d'une autre caisse.</summary>
    public static Core.Exceptions.ValidationException ClientIdAlreadyUsed()
        => new("clientId", "Cet identifiant client est déjà utilisé.");
}
