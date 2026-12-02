using System.Globalization;
using System.Net;
using System.Text.Json;
using Chantier.Core.Entities.Cash;
using Chantier.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;

namespace Chantier.IntegrationTests.Support;

/// <summary>Adresses, corps de requete et lectures directes des tests de la caisse. Donnees fictives seulement.</summary>
public static class CashTestKit
{
    public const string Boxes = "/api/v1/cash-boxes";
    public const string Holders = "/api/v1/cash-holders";
    public const string Categories = "/api/v1/cash-categories";
    public const string Settings = "/api/v1/settings/cash";
    public const string Check = "/api/v1/cash-expenses/check";

    public static string BoxUrl(Guid boxId) => $"{Boxes}/{boxId}";

    public static string LedgerUrl(Guid boxId) => $"{BoxUrl(boxId)}/ledger";

    public static string FundingsUrl(Guid boxId) => $"{BoxUrl(boxId)}/fundings";

    public static string FundingUrl(Guid boxId, Guid fundingId, string action) => $"{FundingsUrl(boxId)}/{fundingId}/{action}";

    public static string ExpensesUrl(Guid boxId) => $"{BoxUrl(boxId)}/expenses";

    public static string ExpenseUrl(Guid boxId, Guid expenseId) => $"{ExpensesUrl(boxId)}/{expenseId}";

    public static string ExpensePhotosUrl(Guid boxId, Guid expenseId) => $"{ExpenseUrl(boxId, expenseId)}/photos";

    public static string PhotoContentUrl(Guid photoId) => $"/api/v1/cash-photos/{photoId}/content";

    public static string Day(DateOnly date) => date.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);

    public static Dictionary<string, object?> OpenBody(
        Guid holderId, Guid siteId, decimal amount = 200_000m, Guid? clientId = null, Action<Dictionary<string, object?>>? overrides = null)
    {
        var body = new Dictionary<string, object?>
        {
            ["clientId"] = clientId ?? Guid.NewGuid(),
            ["holderUserId"] = holderId,
            ["siteId"] = siteId,
            ["amount"] = amount,
            ["paymentMode"] = "Cash",
        };
        overrides?.Invoke(body);
        return body;
    }

    public static Dictionary<string, object?> FundingBody(
        decimal amount, DateOnly date, Guid? clientId = null, Action<Dictionary<string, object?>>? overrides = null)
    {
        var body = new Dictionary<string, object?>
        {
            ["clientId"] = clientId ?? Guid.NewGuid(),
            ["amount"] = amount,
            ["date"] = Day(date),
            ["paymentMode"] = "Cash",
        };
        overrides?.Invoke(body);
        return body;
    }

    public static Dictionary<string, object?> ExpenseBody(
        decimal amount, Guid categoryId, DateOnly date, Guid? clientId = null, Action<Dictionary<string, object?>>? overrides = null)
    {
        var body = new Dictionary<string, object?>
        {
            ["clientId"] = clientId ?? Guid.NewGuid(),
            ["amount"] = amount,
            ["date"] = Day(date),
            ["categoryId"] = categoryId,
            ["noProofReasonCode"] = "VendorWithoutReceipt",
            ["withPhoto"] = false,
        };
        overrides?.Invoke(body);
        return body;
    }

    /// <summary>Corps de correction a partir d'une depense lue (remplacement complet).</summary>
    public static Dictionary<string, object?> CorrectionBody(JsonElement expense, Action<Dictionary<string, object?>>? overrides = null)
    {
        var body = new Dictionary<string, object?>
        {
            ["version"] = expense.GetProperty("version").GetString(),
            ["amount"] = expense.GetProperty("amount").GetDecimal(),
            ["date"] = expense.GetProperty("date").GetString(),
            ["categoryId"] = expense.GetProperty("categoryId").GetGuid(),
            ["tierId"] = Value(expense, "tierId"),
            ["beneficiaryName"] = Value(expense, "tierId") is null ? Value(expense, "beneficiaryName") : null,
            ["note"] = Value(expense, "note"),
            ["noProofReasonCode"] = Value(expense, "noProofReasonCode"),
            ["withPhoto"] = false,
        };
        overrides?.Invoke(body);
        return body;
    }

    private static string? Value(JsonElement element, string name)
        => element.TryGetProperty(name, out var value) && value.ValueKind == JsonValueKind.String ? value.GetString() : null;

    /// <summary>Verifie le statut (le corps est cite en cas d'echec) et renvoie le JSON.</summary>
    public static async Task<JsonElement> ExpectAsync(this Task<HttpResponseMessage> call, HttpStatusCode status)
    {
        var response = await call;
        var text = await response.Content.ReadAsStringAsync();
        Assert.That(response.StatusCode, Is.EqualTo(status), $"{response.RequestMessage?.Method} {response.RequestMessage?.RequestUri?.PathAndQuery} : {text}");
        using var document = JsonDocument.Parse(text.Length == 0 ? "{}" : text);
        return document.RootElement.Clone();
    }

    /// <summary>Verifie le refus : statut et code metier.</summary>
    public static async Task<JsonElement> RefusedAsync(this Task<HttpResponseMessage> call, HttpStatusCode status, string code)
    {
        var problem = await call.ExpectAsync(status);
        Assert.That(problem.GetProperty("code").GetString(), Is.EqualTo(code), problem.GetRawText());
        return problem;
    }

    public static decimal Amount(this JsonElement element, string name) => element.GetProperty(name).GetDecimal();

    public static string Text(this JsonElement element, string name) => element.GetProperty(name).GetString()!;

    public static string[] Marks(this JsonElement element)
        => element.GetProperty("marks").EnumerateArray().Select(mark => mark.GetString()!).ToArray();

    public static JsonElement[] Array(this JsonElement element, string name) => element.GetProperty(name).EnumerateArray().ToArray();

    public static string[] ErrorFields(this JsonElement problem)
        => problem.GetProperty("errors").EnumerateObject().Select(field => field.Name).ToArray();

    public static async Task<T> DbAsync<T>(this ChantierWebApplicationFactory factory, Func<ApplicationDbContext, Task<T>> query)
    {
        await using var scope = factory.Services.CreateAsyncScope();
        return await query(scope.ServiceProvider.GetRequiredService<ApplicationDbContext>());
    }

    /// <summary>Cloture une caisse directement en base (la cloture par l'API arrive a la passe 1B).</summary>
    public static Task<int> CloseBoxDirectlyAsync(this ChantierWebApplicationFactory factory, Guid boxId)
        => factory.DbAsync(db => db.CashBoxes.Where(box => box.Id == boxId)
            .ExecuteUpdateAsync(set => set.SetProperty(box => box.Status, CashBoxStatus.Closed)));

    /// <summary>Force le statut d'une depense en base (le controle arrive a la passe 1B).</summary>
    public static Task<int> SetExpenseStatusAsync(this ChantierWebApplicationFactory factory, Guid expenseId, CashExpenseStatus status)
        => factory.DbAsync(db => db.CashExpenses.Where(expense => expense.Id == expenseId)
            .ExecuteUpdateAsync(set => set.SetProperty(expense => expense.Status, status)));

    public static Task<CashBox> BoxRowAsync(this ChantierWebApplicationFactory factory, Guid boxId)
        => factory.DbAsync(db => db.CashBoxes.AsNoTracking().SingleAsync(box => box.Id == boxId));
}
