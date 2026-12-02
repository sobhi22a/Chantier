using Chantier.Core.Entities.Identity;
using Microsoft.AspNetCore.Identity;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;

namespace Chantier.Infrastructure.SeedData.Demo;

/// <summary>
/// Comptes de demonstration (US-SOCLE-018) : les 8 comptes <c>*.dev</c>, sans chantier ni affectation.
/// <b>Developpement seulement</b> : actif si <c>Seed:Demo = true</c> <b>et</b> environnement Development (<see cref="IsEnabled"/>).
/// <b>Relancable</b> : ne cree que les comptes manquants, ne modifie ni ne supprime jamais l'existant (un mot de passe change reste change).
/// Le mot de passe des comptes vient de <c>Seed:DemoPassword</c> (configuration locale) ; il n'est ni dans ce code, ni journalise.
/// </summary>
public sealed class DemoDataSeeder(
    UserManager<AppUser> users,
    IConfiguration configuration,
    ILogger<DemoDataSeeder> logger)
{
    public const string EnabledKey = "Seed:Demo";
    public const string PasswordKey = "Seed:DemoPassword";

    /// <summary>Deux conditions, jamais une seule : le reglage ET l'environnement de developpement.</summary>
    public static bool IsEnabled(IConfiguration configuration, IHostEnvironment environment)
        => environment.IsDevelopment() && configuration.GetValue<bool>(EnabledKey);

    public async Task SeedAsync()
    {
        var password = configuration[PasswordKey];
        if (string.IsNullOrWhiteSpace(password))
        {
            throw new InvalidOperationException(
                $"{PasswordKey} est absente : renseignez le mot de passe de développement des comptes de démonstration (appsettings.Development.json ou user-secrets).");
        }

        var created = 0;
        foreach (var account in DemoData.Accounts)
        {
            created += await EnsureAccountAsync(account, password) ? 1 : 0;
        }

        // Comptes seulement par nombre : jamais d'identifiant ni de mot de passe dans les journaux.
        logger.LogInformation("Données de démonstration : {Accounts} comptes ajoutés (le reste existait déjà)", created);
    }

    private async Task<bool> EnsureAccountAsync(DemoData.DemoAccount account, string password)
    {
        if (await users.FindByNameAsync(account.UserName) is not null)
        {
            return false;
        }

        // Mot de passe de demonstration : pas de changement obligatoire (il bloquerait tout autre appel et la demo hors ligne).
        var user = AppUser.Create(account.UserName, account.FullName, phoneNumber: account.Phone, mustChangePassword: false);
        var result = await users.CreateAsync(user, password);
        if (!result.Succeeded)
        {
            // Codes seulement (ex. PasswordTooShort) : ni l'identifiant ni le mot de passe.
            throw new InvalidOperationException(
                $"Création d'un compte de démonstration refusée ({string.Join(", ", result.Errors.Select(error => error.Code))}) : vérifiez {PasswordKey} (8 caractères dont un chiffre).");
        }

        var role = await users.AddToRoleAsync(user, account.Role);
        if (!role.Succeeded)
        {
            throw new InvalidOperationException($"Affectation du rôle {account.Role} refusée ({string.Join(", ", role.Errors.Select(error => error.Code))}).");
        }

        return true;
    }
}
