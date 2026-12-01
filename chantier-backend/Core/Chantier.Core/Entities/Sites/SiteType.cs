namespace Chantier.Core.Entities.Sites;

/// <summary>
/// Codes des types d'ouvrage de depart. La liste complete est tenue en base (<see cref="SiteTypeDefinition"/>) : un chantier
/// porte le code de son type, sous forme de chaine.
/// </summary>
public static class SiteType
{
    public const int CodeMaxLength = 50;

    public const string School = "School";
    public const string Housing = "Housing";
    public const string PublicFacility = "PublicFacility";
    public const string Other = "Other";

    public static IReadOnlyList<(string Code, string NameFr, string NameAr)> Defaults { get; } =
    [
        (School, "École", "مدرسة"),
        (Housing, "Logements", "سكنات"),
        (PublicFacility, "Équipement public", "مرفق عمومي"),
        (Other, "Autre", "أخرى"),
    ];
}
