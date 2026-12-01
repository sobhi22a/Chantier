using System.Globalization;
using System.Text.RegularExpressions;
using Chantier.Core.Abstractions;
using Chantier.Core.Materials;
using Microsoft.Extensions.Options;

namespace Chantier.Infrastructure.Storage;

/// <summary>
/// Stockage des photos sur disque (ADR 0004, 0013), <b>hors de tout dossier servi par le web</b>. Un fichier est ecrit dans <c>.staging</c> puis deplace sous une cle
/// <b>aleatoire</b> <c>chantier/annee/mois/guid.jpg</c> : le nom ne vient jamais du client. Une cle est controlee avant toute lecture : aucun chemin ne peut sortir
/// de la racine (<c>..</c>, chemin absolu, separateur inattendu).
/// </summary>
public sealed partial class FileSystemPhotoStorage : IPhotoStorage
{
    private const string StagingFolder = ".staging";

    private readonly string _root;

    public FileSystemPhotoStorage(IOptions<PhotoStorageOptions> options)
    {
        _root = Path.GetFullPath(options.Value.PhotosRoot);
        Directory.CreateDirectory(Path.Combine(_root, StagingFolder));
    }

    [GeneratedRegex(@"^[0-9a-f]{32}/\d{4}/\d{2}/[0-9a-f]{32}\.jpg$")]
    private static partial Regex KeyPattern();

    public Task<IStagedPhoto> StageAsync(CancellationToken cancellationToken = default)
    {
        var path = Path.Combine(_root, StagingFolder, Guid.NewGuid().ToString("N") + ".part");
        var stream = new FileStream(path, FileMode.CreateNew, FileAccess.Write, FileShare.None, 16 * 1024, FileOptions.Asynchronous);
        return Task.FromResult<IStagedPhoto>(new StagedPhoto(path, stream));
    }

    public async Task<string> CommitAsync(IStagedPhoto staged, Guid siteId, DateTimeOffset at, CancellationToken cancellationToken = default)
    {
        var file = (StagedPhoto)staged;
        await file.CloseAsync();

        var key = string.Create(
            CultureInfo.InvariantCulture,
            $"{siteId:N}/{at.UtcDateTime:yyyy}/{at.UtcDateTime:MM}/{Guid.NewGuid():N}.jpg");
        var target = Resolve(key) ?? throw new InvalidOperationException("Clé de stockage invalide.");

        Directory.CreateDirectory(Path.GetDirectoryName(target)!);
        File.Move(file.Path, target);
        return key;
    }

    public Stream? OpenRead(string storageKey)
    {
        var path = Resolve(storageKey);
        return path is not null && File.Exists(path)
            ? new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.Read, 16 * 1024, FileOptions.Asynchronous | FileOptions.SequentialScan)
            : null;
    }

    public Task DeleteAsync(string storageKey, CancellationToken cancellationToken = default)
    {
        if (Resolve(storageKey) is { } path)
        {
            File.Delete(path);
        }

        return Task.CompletedTask;
    }

    public bool Exists(string storageKey) => Resolve(storageKey) is { } path && File.Exists(path);

    public IEnumerable<string> EnumerateKeys()
    {
        foreach (var path in Directory.EnumerateFiles(_root, "*.jpg", SearchOption.AllDirectories))
        {
            var key = Path.GetRelativePath(_root, path).Replace(Path.DirectorySeparatorChar, '/');
            if (KeyPattern().IsMatch(key))
            {
                yield return key;
            }
        }
    }

    public int DeleteStaleStagingFiles(TimeSpan olderThan)
    {
        var limit = DateTime.UtcNow - olderThan;
        var deleted = 0;
        foreach (var path in Directory.EnumerateFiles(Path.Combine(_root, StagingFolder), "*.part"))
        {
            try
            {
                if (File.GetLastWriteTimeUtc(path) < limit)
                {
                    File.Delete(path);
                    deleted++;
                }
            }
            catch (IOException)
            {
                // Fichier en cours d'ecriture ou verrouille : il sera revu au prochain passage.
            }
        }

        return deleted;
    }

    /// <summary>Chemin complet d'une cle, ou <c>null</c> si elle n'a pas la forme attendue ou sortirait de la racine.</summary>
    private string? Resolve(string key)
    {
        if (!KeyPattern().IsMatch(key))
        {
            return null;
        }

        var full = Path.GetFullPath(Path.Combine(_root, key));
        return full.StartsWith(_root + Path.DirectorySeparatorChar, StringComparison.Ordinal) ? full : null;
    }

    private sealed class StagedPhoto(string path, FileStream stream) : IStagedPhoto
    {
        private bool _closed;

        public string Path { get; } = path;

        public Stream Stream => stream;

        public async ValueTask CloseAsync()
        {
            if (!_closed)
            {
                _closed = true;
                await stream.FlushAsync();
                await stream.DisposeAsync();
            }
        }

        public async ValueTask DisposeAsync()
        {
            await CloseAsync();
            File.Delete(Path); // deja deplace apres un CommitAsync : sans effet
        }
    }
}
