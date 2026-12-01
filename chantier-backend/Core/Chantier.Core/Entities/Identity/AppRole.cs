using Microsoft.AspNetCore.Identity;

namespace Chantier.Core.Entities.Identity;

public class AppRole : IdentityRole<Guid>
{
    public AppRole()
    {
    }

    public AppRole(string name)
    {
        Id = Guid.CreateVersion7();
        Name = name;
    }

    public const int NameMaxLength = 50;
    public const int DescriptionMaxLength = 200;

    /// <summary>Description libre ; les roles fixes sont decrits par les traductions des clients.</summary>
    public string? Description { get; set; }

    public DateTimeOffset? CreatedAt { get; set; }

    public Guid? CreatedBy { get; set; }

    public DateTimeOffset? UpdatedAt { get; set; }

    public Guid? UpdatedBy { get; set; }
}
