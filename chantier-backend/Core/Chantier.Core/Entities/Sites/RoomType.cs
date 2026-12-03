namespace Chantier.Core.Entities.Sites;

/// <summary>
/// Codes des types de local de depart. La liste est tenue en base (<see cref="RoomTypeDefinition"/>) ; une zone garde le
/// <b>code</b> de son type, qui ne change jamais, meme si le type est renomme.
/// </summary>
public static class RoomType
{
    public const int CodeMaxLength = 50;

    public const string Classroom = "Classroom";
    public const string Corridor = "Corridor";
    public const string Canteen = "Canteen";
    public const string Refectory = "Refectory";
    public const string Kitchen = "Kitchen";
    public const string Office = "Office";
    public const string Sanitary = "Sanitary";
    public const string TechnicalRoom = "TechnicalRoom";
    public const string Facade = "Facade";
    public const string Floor = "Floor";
    public const string Apartment = "Apartment";
    public const string Bedroom = "Bedroom";

    /// <summary>Seul type qui accepte un libelle libre : il reste toujours disponible.</summary>
    public const string Other = "Other";

    /// <summary>Types de depart (traductions arabes a faire relire, H-19).</summary>
    public static readonly IReadOnlyList<(string Code, string NameFr, string NameAr)> Defaults =
    [
        (Classroom, "Classe", "قسم"),
        (Corridor, "Couloir", "رواق"),
        (Canteen, "Cantine", "مطعم مدرسي"),
        (Refectory, "Réfectoire", "قاعة الأكل"),
        (Kitchen, "Cuisine", "مطبخ"),
        (Office, "Bureau", "مكتب"),
        (Sanitary, "Sanitaires", "مرافق صحية"),
        (TechnicalRoom, "Local technique", "محل تقني"),
        (Facade, "Façade", "واجهة"),
        (Floor, "Étage", "طابق"),
        (Apartment, "Appartement", "شقة"),
        (Bedroom, "Chambre", "غرفة"),
        (Other, "Autre", "آخر"),
    ];
}
