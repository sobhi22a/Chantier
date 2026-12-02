namespace Chantier.Core.Cash;

/// <summary>Reglages de la caisse (section <c>Cash</c>) : valeurs parametrables, jamais codees en dur ailleurs.</summary>
public sealed class CashOptions
{
    public const string SectionName = "Cash";

    /// <summary>
    /// Ouverture de caisse permise (A-14). <b>Fermee par defaut</b> : tant que la cloture n'existe pas, une caisse ouverte ne peut plus etre fermee.
    /// Activee en developpement et en preproduction ; en production, un geste delibere.
    /// </summary>
    public bool AllowOpening { get; set; }

    /// <summary>Une depense datee de plus de ce nombre de jours avant sa saisie est marquee « ancienne » (H-CAI-08).</summary>
    public int OldExpenseDays { get; set; } = 7;

    /// <summary>A partir de ce montant, une depense est marquee « gros montant » ; vide : aucune marque (H-CAI-04, aucun montant invente).</summary>
    public decimal? LargeAmountThreshold { get; set; }

    public int MaxPhotosPerExpense { get; set; } = 5;

    public CashReasonLists Reasons { get; set; } = new();
}

/// <summary>
/// Listes de motifs ; « Other » impose une remarque. Listes ouvertes : un client affiche tel quel un code qu'il ne connait pas.
/// Valeurs par defaut en code : ne pas les surcharger par un tableau de configuration (le binder ajoute aux tableaux au lieu de les remplacer).
/// </summary>
public sealed class CashReasonLists
{
    /// <summary>Depense sans photo (la remarque de la depense sert de remarque pour « Other »).</summary>
    public string[] NoProof { get; set; } = ["VendorWithoutReceipt", "PrivateTransporter", "ReceiptLost", "PaidInHand", "Other"];

    public string[] ExpenseCancellation { get; set; } = ["EntryError", "Duplicate", "GoodsReturned", "WrongBox", "Other"];

    public string[] ExpenseRejection { get; set; } = ["Unjustified", "NotAllowed", "WrongAmount", "Duplicate", "Other"];

    public string[] FundingDispute { get; set; } = [CashRules.WrongAmountReason, "NothingReceived", "WrongBox", "Other"];
}
