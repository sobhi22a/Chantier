namespace Chantier.Core.Exceptions;

/// <summary>Regle metier violee : 422 avec un <c>code</c> stable.</summary>
public sealed class DomainRuleException : DomainException
{
    public DomainRuleException(string code, string message) : base(code, message)
    {
    }

    /// <summary>
    /// Action groupee refusee en entier (tout ou rien) : identifiant de chaque element refuse, puis ses codes. Renvoye dans le champ <c>errors</c>.
    /// </summary>
    public IReadOnlyDictionary<string, string[]>? Errors { get; init; }
}
