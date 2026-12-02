using Chantier.Core.Cash;
using Chantier.Core.Entities.Cash;
using Chantier.Core.Exceptions;
using Chantier.Core.Materials;
using Chantier.Core.Validation;
using static Chantier.Core.Entities.Cash.CashExpenseStatus;
using static Chantier.Core.Entities.Cash.CashTransferKind;
using static Chantier.Core.Entities.Cash.CashTransferStatus;

namespace Chantier.UnitTests.Cash;

/// <summary>Cas chiffres de la story « caisse par chef de chantier » (calculs 1, 2, 5, 7 ; §1, §2, §2 bis, §6), repris tels quels.</summary>
[TestFixture]
public class CashTotalsTests
{
    private static CashTransferSum Fund(decimal amount, CashTransferStatus status = Confirmed) => new(Funding, status, amount);

    private static CashTransferSum Give(decimal amount, CashTransferStatus status) => new(Return, status, amount);

    private static CashExpenseSum Spend(decimal amount, CashExpenseStatus status = Submitted) => new(status, amount);

    private static CashTotals Totals(CashTransferSum[] transfers, params CashExpenseSum[] expenses) => CashTotals.Compute(transfers, expenses);

    [Test]
    public void Story_case_1_life_of_the_two_boxes_line_by_line()
    {
        var k1 = new[]
        {
            (Totals([Fund(200_000m, AwaitingConfirmation)]), 0m),
            (Totals([Fund(200_000m)]), 200_000m),
            (Totals([Fund(200_000m)], Spend(45_000m)), 155_000m),
            (Totals([Fund(200_000m)], Spend(45_000m, Approved)), 155_000m),
            (Totals([Fund(200_000m)], Spend(45_000m, Approved), Spend(12_500.50m)), 142_499.50m),
            (Totals([Fund(200_000m)], Spend(45_000m, Approved), Spend(12_500.50m), Spend(8_000m)), 134_499.50m),
            (Totals([Fund(200_000m)], Spend(45_000m, Approved), Spend(12_500.50m), Spend(8_000m, NeedsInfo)), 134_499.50m),
            (Totals([Fund(200_000m)], Spend(45_000m, Approved), Spend(12_500.50m), Spend(8_000m, Rejected)), 142_499.50m),
            (Totals([Fund(200_000m), Fund(50_000m, AwaitingConfirmation)], Spend(45_000m, Approved), Spend(12_500.50m), Spend(8_000m, Rejected)), 142_499.50m),
            (Totals([Fund(200_000m), Fund(50_000m)], Spend(45_000m, Approved), Spend(12_500.50m), Spend(8_000m, Rejected)), 192_499.50m),
        };
        var k2 = Totals([Fund(60_000m)], Spend(3_750.25m));

        Assert.Multiple(() =>
        {
            foreach (var (totals, expected) in k1)
            {
                Assert.That(totals.Balance, Is.EqualTo(expected));
            }

            Assert.That(k2.Balance, Is.EqualTo(56_249.75m));
            Assert.That(k1[^1].Item1.Balance + k2.Balance, Is.EqualTo(248_749.25m));
            Assert.That(k1[^1].Item1.ReceivedAmount + k2.ReceivedAmount - k1[^1].Item1.SpentAmount - k2.SpentAmount, Is.EqualTo(248_749.25m), "310 000,00 - 61 250,75");
        });
    }

    [Test]
    public void Story_case_2_overdraft_late_confirmation_common_expense_and_thirds()
    {
        Assert.Multiple(() =>
        {
            Assert.That(Totals([Fund(5_000m)], Spend(6_000m)).Balance, Is.EqualTo(-1_000m));
            Assert.That(Totals([Fund(5_000m), Fund(20_000m, AwaitingConfirmation)], Spend(6_000m)).Balance, Is.EqualTo(-1_000m));
            Assert.That(Totals([Fund(5_000m), Fund(20_000m)], Spend(6_000m)).Balance, Is.EqualTo(19_000m));
            Assert.That(Totals([Fund(1_000m), Fund(20_000m)], Spend(6_000m)).Balance, Is.EqualTo(15_000m));
            Assert.That(Totals([Fund(1_000m)], Spend(6_000m)).Balance, Is.EqualTo(-5_000m));
            Assert.That(Totals([Fund(5_000m)], Spend(3_000m), Spend(3_000m)).Balance, Is.EqualTo(-1_000m));
            Assert.That(Totals([Fund(2_000m)], Spend(3_000m)).Balance + Totals([Fund(10_000m)]).Balance, Is.EqualTo(9_000m));
            Assert.That(192_499.50m + Totals([], Spend(4_000m)).Balance, Is.EqualTo(188_499.50m));
            Assert.That(56_249.75m + Totals([], Spend(3_000.50m)).Balance, Is.EqualTo(53_249.25m));
            Assert.That(Totals([Fund(100m)], Spend(33.33m), Spend(33.33m), Spend(33.33m)).Balance, Is.EqualTo(0.01m));
        });
    }

    [Test]
    public void Story_case_2_bis_a_pending_return_lowers_only_the_available_amount()
    {
        var pending = Totals([Fund(192_499.50m), Give(20_000m, AwaitingConfirmation)]);
        var confirmed = Totals([Fund(192_499.50m), Give(20_000m, Confirmed)]);
        var disputed = Totals([Fund(192_499.50m), Give(20_000m, Disputed)]);

        Assert.Multiple(() =>
        {
            Assert.That((pending.Balance, pending.Available, pending.PendingReturnAmount), Is.EqualTo((192_499.50m, 172_499.50m, 20_000m)));
            Assert.That((confirmed.Balance, confirmed.Available, confirmed.ReturnedAmount), Is.EqualTo((172_499.50m, 172_499.50m, 20_000m)));
            Assert.That((disputed.Balance, disputed.Available), Is.EqualTo((192_499.50m, 192_499.50m)));
        });
    }

    [Test]
    public void Story_case_6_spent_equals_approved_plus_to_control_and_rejected_is_apart()
    {
        var k1 = Totals(
            [Fund(200_000m), Fund(50_000m)],
            Spend(45_000m, Approved), Spend(12_500.50m), Spend(8_000m, Rejected), Spend(999m, CashExpenseStatus.Cancelled));

        Assert.Multiple(() =>
        {
            Assert.That(k1.ReceivedAmount, Is.EqualTo(250_000m));
            Assert.That(k1.SpentAmount, Is.EqualTo(57_500.50m));
            Assert.That(k1.Balance, Is.EqualTo(192_499.50m));
            Assert.That((k1.ToControlCount, k1.ToControlAmount), Is.EqualTo((1, 12_500.50m)));
            Assert.That(k1.RejectedAmount, Is.EqualTo(8_000m));
            Assert.That(k1.SpentAmount, Is.EqualTo(45_000m + k1.ToControlAmount));
        });
    }

    [Test]
    public void Only_counted_expenses_keep_their_overdraft_mark_in_the_box_totals()
    {
        var totals = CashTotals.Compute(
            [],
            [
                new CashExpenseSum(Submitted, 10m, 2, 1), new CashExpenseSum(Approved, 5m, 1, 1), new CashExpenseSum(CashExpenseStatus.Cancelled, 7m, 1, 1),
                new CashExpenseSum(Rejected, 3m, 1, 1),
            ]);

        Assert.Multiple(() =>
        {
            Assert.That(totals.OverdraftCount, Is.EqualTo(2));
            Assert.That(totals.ToControlCount, Is.EqualTo(2));
            Assert.That(totals.Balance, Is.EqualTo(-15m));
        });
    }

    private sealed record Line(DateOnly Date, DateTimeOffset CreatedAt, Guid Id, decimal Effect, string Name) : ICashLedgerEntry;

    [Test]
    public void The_ledger_follows_the_operation_date_then_the_arrival_and_ends_on_the_balance()
    {
        var arrival = new DateTimeOffset(2026, 11, 30, 8, 0, 0, TimeSpan.Zero);
        Line New(int day, int minute, decimal effect, string name) => new(new DateOnly(2026, 11, day), arrival.AddMinutes(minute), Chantier.Core.Entities.Common.MonotonicGuid.Next(), effect, name);
        var funding = New(23, 0, CashLedger.Effect(Funding, Confirmed, 200_000m), "ALM-001");
        var late = New(26, 1, CashLedger.Effect(Submitted, 12_500.50m), "DEC-002");
        var early = New(24, 2, CashLedger.Effect(Approved, 45_000m), "DEC-001");
        var rejected = New(28, 3, CashLedger.Effect(Rejected, 8_000m), "DEC-003");
        var pending = New(29, 4, CashLedger.Effect(Funding, AwaitingConfirmation, 50_000m), "ALM-002");

        var ledger = CashLedger.Build([pending, late, rejected, funding, early]);

        Assert.Multiple(() =>
        {
            Assert.That(ledger.Select(line => line.Entry.Name), Is.EqualTo(new[] { "ALM-001", "DEC-001", "DEC-002", "DEC-003", "ALM-002" }));
            Assert.That(ledger.Select(line => line.BalanceAfter), Is.EqualTo(new[] { 200_000m, 155_000m, 142_499.50m, 142_499.50m, 142_499.50m }));
            Assert.That(CashLedger.Effect(Return, Confirmed, 10m), Is.EqualTo(-10m));
            Assert.That(CashLedger.Effect(CashExpenseStatus.Cancelled, 10m), Is.Zero);
        });
    }
}

/// <summary>Regles de saisie et transitions de la caisse, sans base.</summary>
[TestFixture]
public class CashRulesTests
{
    private static readonly DateOnly Today = new(2026, 12, 1);

    [TestCase(null, false)]
    [TestCase("0", false)]
    [TestCase("-5", false)]
    [TestCase("100.005", false)]
    [TestCase("1000000000000", false)]
    [TestCase("999999999999.99", true)]
    [TestCase("12500.50", true)]
    [TestCase("100.000", true)]
    [TestCase("0.01", true)]
    public void An_amount_is_positive_with_two_decimals_at_most_and_is_never_rounded(string? text, bool accepted)
    {
        var errors = new ErrorCollector();
        var amount = text is null ? (decimal?)null : decimal.Parse(text, System.Globalization.CultureInfo.InvariantCulture);

        var checkedAmount = CashRules.CheckAmount(amount, "amount", errors);

        Assert.Multiple(() =>
        {
            Assert.That(errors.HasErrors, Is.Not.EqualTo(accepted));
            Assert.That(checkedAmount, Is.EqualTo(amount ?? 0m), "jamais d'arrondi silencieux");
        });
    }

    [Test]
    public void A_date_is_complete_and_never_after_the_algerian_day()
    {
        // 02/12 a 00 h 30 a Alger = 01/12 a 23 h 30 UTC : une depense datee du 02/12 est acceptee.
        var algiers = AlgeriaDate.Of(new DateTimeOffset(2026, 12, 1, 23, 30, 0, TimeSpan.Zero));
        string? Code(DateOnly? date, DateOnly today)
        {
            var errors = new ErrorCollector();
            CashRules.CheckDate(date, today, "date", errors);
            try
            {
                errors.ThrowIfAny();
                return null;
            }
            catch (ValidationException exception)
            {
                return exception.Code;
            }
        }

        Assert.Multiple(() =>
        {
            Assert.That(algiers, Is.EqualTo(new DateOnly(2026, 12, 2)));
            Assert.That(Code(new DateOnly(2026, 12, 2), algiers), Is.Null);
            Assert.That(Code(new DateOnly(2026, 12, 2), Today), Is.EqualTo("DATE_INVALIDE"));
            Assert.That(Code(null, Today), Is.EqualTo("DATE_INVALIDE"));
            Assert.That(Code(new DateOnly(2020, 1, 1), Today), Is.Null, "aucune limite dans le passé");
        });
    }

    private static CashBox NewBox() => CashBox.Open(Guid.NewGuid(), Guid.NewGuid(), "CAI-001", Today, null, Guid.NewGuid(), null);

    private static CashTransfer NewFunding() => CashTransfer.Funding(
        NewBox(), "ALM-001", new ValidatedCashTransfer(100m, Today, PaymentMode.Cash, null, null), Guid.NewGuid(), null);

    private static ValidatedCashExpense Fields(decimal amount = 100m, string? note = null) => new(amount, Today, Guid.NewGuid(), null, null, note, "ReceiptLost");

    private static string CodeOf(Action action) => Assert.Throws<DomainRuleException>(action)!.Code;

    [Test]
    public void A_funding_follows_its_only_transitions()
    {
        var by = Guid.NewGuid();
        var at = DateTimeOffset.UtcNow;
        var confirmed = NewFunding();
        var disputed = NewFunding();
        var cancelled = NewFunding();
        Assert.Multiple(() =>
        {
            Assert.That(confirmed.Confirm(by, at), Is.True);
            Assert.That(confirmed.Confirm(by, at), Is.False);
            Assert.That(CodeOf(() => confirmed.Cancel("x", by, at)), Is.EqualTo("TRANSITION_INTERDITE"));
            Assert.That(CodeOf(() => confirmed.Dispute("Other", "x", null, by, at)), Is.EqualTo("TRANSITION_INTERDITE"));
            Assert.That(disputed.Dispute("NothingReceived", null, null, by, at), Is.True);
            Assert.That(CodeOf(() => disputed.Confirm(by, at)), Is.EqualTo("TRANSITION_INTERDITE"));
            Assert.That(disputed.Cancel("x", by, at), Is.True);
            Assert.That(cancelled.Cancel("x", by, at), Is.True);
            Assert.That(cancelled.Cancel("x", by, at), Is.False);
            Assert.That(CodeOf(() => cancelled.Confirm(by, at)), Is.EqualTo("TRANSITION_INTERDITE"));
        });
    }

    [Test]
    public void An_expense_is_corrected_and_cancelled_only_while_not_controlled()
    {
        var box = NewBox();
        var expense = CashExpense.Create(box, "DEC-001", Fields(), Guid.NewGuid(), null);
        var changes = expense.Correct(Fields(120m, "plus cher") with { CategoryId = expense.CategoryId });
        var none = expense.Correct(Fields(120m, "plus cher") with { CategoryId = expense.CategoryId });

        Assert.Multiple(() =>
        {
            Assert.That(changes.Select(change => (change.Field, change.Old, change.New)), Is.EqualTo(new (string, string?, string?)[] { ("amount", "100.00", "120.00"), ("note", null, "plus cher") }));
            Assert.That(none, Is.Empty);
            Assert.That(expense.Cancel("EntryError", null, Guid.NewGuid(), DateTimeOffset.UtcNow), Is.True);
            Assert.That(expense.Cancel("EntryError", null, Guid.NewGuid(), DateTimeOffset.UtcNow), Is.False);
            Assert.That(CodeOf(() => expense.Correct(Fields())), Is.EqualTo("TRANSITION_INTERDITE"));
            Assert.That(CodeOf(expense.EnsureAcceptsPhoto), Is.EqualTo("TRANSITION_INTERDITE"));
        });
    }

    [Test]
    public void The_threshold_changes_only_when_it_differs()
    {
        var box = NewBox();

        Assert.Multiple(() =>
        {
            Assert.That(box.SetThreshold(10m), Is.True);
            Assert.That(box.SetThreshold(10.00m), Is.False);
            Assert.That(box.SetThreshold(null), Is.True);
            Assert.DoesNotThrow(box.EnsureOpen);
        });
    }
}

/// <summary>Marques et doublons de la caisse.</summary>
[TestFixture]
public class CashMarksTests
{
    private static readonly DateOnly Opened = new(2026, 11, 1);
    private static readonly DateOnly Entered = new(2026, 12, 1);

    private static CashExpenseMarkInput Expense(
        CashExpenseStatus status = Submitted, decimal amount = 100m, DateOnly? date = null, bool overdraft = false, string? noProof = "ReceiptLost", int photos = 0, int pending = 0)
        => new(status, amount, date ?? Entered, overdraft, noProof, photos, pending, Opened, Entered);

    private static IReadOnlyList<CashExpenseMark> Marks(CashExpenseMarkInput expense, decimal? large = null, bool duplicate = false)
        => CashMarks.ForExpense(expense, new CashOptions { LargeAmountThreshold = large }, duplicate);

    [Test]
    public void A_box_is_low_only_strictly_below_its_threshold()
    {
        IReadOnlyList<CashBoxMark> Box(decimal balance, decimal? threshold, CashBoxStatus status = CashBoxStatus.Open, bool active = true)
            => CashMarks.ForBox(status, balance, threshold, 0, 0m, 0m, active);

        Assert.Multiple(() =>
        {
            Assert.That(Box(19_999.99m, 20_000m), Is.EqualTo(new[] { CashBoxMark.LowBalance }));
            Assert.That(Box(20_000m, 20_000m), Is.Empty);
            Assert.That(Box(1m, null), Is.Empty, "sans seuil, aucune marque");
            Assert.That(Box(-1m, null), Is.EqualTo(new[] { CashBoxMark.Negative }));
            Assert.That(Box(0m, 10m, CashBoxStatus.Closed, active: false), Is.Empty);
            Assert.That(Box(0m, null, active: false), Is.EqualTo(new[] { CashBoxMark.HolderDisabled }));
            Assert.That(CashMarks.ForBox(CashBoxStatus.Open, 0m, null, 1, 5m, 0m, true), Is.EqualTo(new[] { CashBoxMark.Overdraft, CashBoxMark.PendingConfirmation }));
        });
    }

    [Test]
    public void Proof_marks_tell_a_missing_receipt_from_a_photo_on_its_way()
    {
        Assert.Multiple(() =>
        {
            Assert.That(Marks(Expense()), Is.EqualTo(new[] { CashExpenseMark.NoProof }));
            Assert.That(Marks(Expense(noProof: null)), Is.EqualTo(new[] { CashExpenseMark.PhotoPending }));
            Assert.That(Marks(Expense(noProof: null, photos: 1)), Is.Empty);
            Assert.That(Marks(Expense(noProof: null, photos: 1, pending: 1)), Is.EqualTo(new[] { CashExpenseMark.PhotoPending }));
            Assert.That(Marks(Expense(photos: 1)), Is.Empty);
        });
    }

    [Test]
    public void Large_old_and_cancelled_expenses()
    {
        var received = Expense(noProof: null, photos: 1);

        Assert.Multiple(() =>
        {
            Assert.That(Marks(received), Is.Empty, "aucun seuil de gros montant : aucune marque");
            Assert.That(Marks(received, large: 100m), Is.EqualTo(new[] { CashExpenseMark.LargeAmount }));
            Assert.That(Marks(received with { Date = new DateOnly(2026, 11, 24) }), Is.Empty, "7 jours : sans message");
            Assert.That(Marks(received with { Date = new DateOnly(2026, 11, 23) }), Is.EqualTo(new[] { CashExpenseMark.Old }));
            Assert.That(Marks(received with { Date = Opened.AddDays(-1), EntryDay = Opened }), Is.EqualTo(new[] { CashExpenseMark.Old }), "avant l'ouverture");
            Assert.That(Marks(Expense(CashExpenseStatus.Cancelled, overdraft: true), duplicate: true), Is.Empty);
            Assert.That(Marks(Expense(overdraft: true), duplicate: true), Is.EqualTo(new[] { CashExpenseMark.Overdraft, CashExpenseMark.NoProof, CashExpenseMark.PossibleDuplicate }));
        });
    }

    [Test]
    public void A_duplicate_has_the_same_amount_date_category_and_beneficiary_when_both_have_one()
    {
        var category = Guid.NewGuid();
        var person = Guid.NewGuid();
        CashExpenseFingerprint Print(string? name = null, Guid? tier = null, decimal amount = 5m) => new(amount, Entered, category, tier, name);

        Assert.Multiple(() =>
        {
            Assert.That(CashDuplicates.IsPossibleDuplicate(Print("Transporteur Kappa"), Print("transporteur  kappa")), Is.True);
            Assert.That(CashDuplicates.IsPossibleDuplicate(Print("Kappa"), Print("Lambda")), Is.False);
            Assert.That(CashDuplicates.IsPossibleDuplicate(Print("Kappa"), Print()), Is.True);
            Assert.That(CashDuplicates.IsPossibleDuplicate(Print("A", person), Print("B", person)), Is.True);
            Assert.That(CashDuplicates.IsPossibleDuplicate(Print("A", person), Print("A", Guid.NewGuid())), Is.False);
            Assert.That(CashDuplicates.IsPossibleDuplicate(Print(), Print(amount: 6m)), Is.False);
        });
    }

    [Test]
    public void Fundings_are_duplicates_in_one_box_for_the_same_amount_and_day_unless_cancelled()
    {
        var box = Guid.NewGuid();
        var one = Guid.NewGuid();
        var two = Guid.NewGuid();

        var found = CashDuplicates.DuplicatedFundings(
        [
            (one, box, 5m, Entered, Confirmed), (two, box, 5m, Entered, AwaitingConfirmation), (Guid.NewGuid(), box, 5m, Entered, CashTransferStatus.Cancelled),
            (Guid.NewGuid(), Guid.NewGuid(), 5m, Entered, Confirmed), (Guid.NewGuid(), box, 5m, Entered.AddDays(-1), Confirmed),
        ]);

        Assert.That(found, Is.EquivalentTo(new[] { one, two }));
    }
}
