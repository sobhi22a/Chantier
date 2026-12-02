using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Chantier.Infrastructure.Services.Cash;

/// <summary>
/// Unite de travail d'une action de caisse (A-12), au-dessus de <see cref="DbTransactions"/> : ligne, numero, historique et totaux dans <b>une seule</b>
/// transaction ; toute exception annule tout, numero compris.
/// <para>
/// Une action fait deux <c>SaveChanges</c> (la ligne, puis les totaux). Si une autre ecriture a change la version d'une ligne entre sa lecture et son
/// ecriture (« toucher » d'une affectation, qui ne prend pas le verrou de la caisse) ou si un index unique a tranche une course, rejouer le corps dans la
/// meme transaction relirait sa propre premiere ecriture et sauterait le recalcul : <b>toute la transaction</b> est donc annulee puis rejouee, contexte
/// vide. Les actions sont idempotentes (<c>clientId</c>, transitions deja atteintes). Une transaction rejointe (synchronisation) appartient a
/// l'appelant : c'est lui qui la rejoue.
/// </para>
/// </summary>
internal static class CashWrites
{
    public const int MaxAttempts = 3;

    public static async Task<T> RunAsync<T>(ApplicationDbContext db, Func<Task<T>> action, CancellationToken cancellationToken)
    {
        var owned = db.Database.CurrentTransaction is null;
        for (var attempt = 1; ; attempt++)
        {
            try
            {
                if (owned)
                {
                    // Rien de lu avant les verrous ne sert a decider : une entite deja suivie garderait ses anciennes valeurs.
                    db.ChangeTracker.Clear();
                }

                return await DbTransactions.RunAsync(db, action, cancellationToken);
            }
            catch (DbUpdateException exception) when (owned && attempt < MaxAttempts
                && (exception is DbUpdateConcurrencyException || exception.IsUniqueViolation()))
            {
                // La transaction est annulee a la sortie : nouvel essai avec des lectures neuves.
            }
        }
    }
}
