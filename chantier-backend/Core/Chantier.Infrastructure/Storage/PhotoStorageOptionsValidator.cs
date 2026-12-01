using Chantier.Core.Materials;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Options;

namespace Chantier.Infrastructure.Storage;

/// <summary>
/// En production, la racine des photos est un <b>chemin absolu hors du dossier de l'application</b> (R2-10) : un chemin relatif suit le dossier de lancement, donc le
/// dossier de deploiement (ecrase a chaque mise a jour, a cote des cles de protection). Le demarrage est refuse sinon.
/// </summary>
public sealed class PhotoStorageOptionsValidator(IHostEnvironment environment) : IValidateOptions<PhotoStorageOptions>
{
    public ValidateOptionsResult Validate(string? name, PhotoStorageOptions options)
    {
        if (!environment.IsProduction())
        {
            return ValidateOptionsResult.Success;
        }

        if (string.IsNullOrWhiteSpace(options.PhotosRoot) || !Path.IsPathRooted(options.PhotosRoot))
        {
            return ValidateOptionsResult.Fail("Storage:PhotosRoot doit être un chemin absolu en production (volume dédié et sauvegardé, hors du dossier de l'application).");
        }

        var root = Path.GetFullPath(options.PhotosRoot);
        var content = Path.GetFullPath(environment.ContentRootPath);
        var application = Path.GetFullPath(AppContext.BaseDirectory);
        if (IsInside(root, content) || IsInside(root, application))
        {
            return ValidateOptionsResult.Fail("Storage:PhotosRoot ne doit pas se trouver dans le dossier de l'application : il serait écrasé à chaque déploiement.");
        }

        return ValidateOptionsResult.Success;
    }

    private static bool IsInside(string path, string folder)
    {
        var prefix = folder.TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar;
        return (path.TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar).StartsWith(prefix, StringComparison.OrdinalIgnoreCase);
    }
}
