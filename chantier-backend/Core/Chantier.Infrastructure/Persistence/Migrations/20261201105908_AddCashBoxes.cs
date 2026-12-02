using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Chantier.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddCashBoxes : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AlterColumn<Guid>(
                name: "DeliveryId",
                table: "Photos",
                type: "uniqueidentifier",
                nullable: true,
                oldClrType: typeof(Guid),
                oldType: "uniqueidentifier");

            migrationBuilder.AddColumn<Guid>(
                name: "CashExpenseId",
                table: "Photos",
                type: "uniqueidentifier",
                nullable: true);

            migrationBuilder.CreateTable(
                name: "CashBoxes",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    SiteId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    HolderUserId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Number = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: false),
                    Status = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false),
                    OpenedOn = table.Column<DateOnly>(type: "date", nullable: false),
                    ClosedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    ClosedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    LowBalanceThreshold = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: true),
                    Balance = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                    PendingFundingAmount = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                    PendingReturnAmount = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                    ReceivedAmount = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                    ReturnedAmount = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                    SpentAmount = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                    ToControlCount = table.Column<int>(type: "int", nullable: false),
                    ToControlAmount = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                    RejectedAmount = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                    OverdraftCount = table.Column<int>(type: "int", nullable: false),
                    LastHolderOperationAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    ClientId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    ClientCreatedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    CreatedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: false),
                    CreatedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    UpdatedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    UpdatedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    DeletedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    DeletedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    RowVersion = table.Column<byte[]>(type: "rowversion", rowVersion: true, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CashBoxes", x => x.Id);
                    table.ForeignKey(
                        name: "FK_CashBoxes_Sites_SiteId",
                        column: x => x.SiteId,
                        principalTable: "Sites",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_CashBoxes_Users_HolderUserId",
                        column: x => x.HolderUserId,
                        principalTable: "Users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "CashCategories",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    NameFr = table.Column<string>(type: "nvarchar(100)", maxLength: 100, nullable: false),
                    NameAr = table.Column<string>(type: "nvarchar(100)", maxLength: 100, nullable: true),
                    NormalizedName = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: false),
                    RequiresPerson = table.Column<bool>(type: "bit", nullable: false),
                    RequiresNote = table.Column<bool>(type: "bit", nullable: false),
                    SystemCode = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: true),
                    SortOrder = table.Column<int>(type: "int", nullable: false),
                    IsActive = table.Column<bool>(type: "bit", nullable: false),
                    CreatedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: false),
                    CreatedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    UpdatedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    UpdatedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    DeletedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    DeletedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    RowVersion = table.Column<byte[]>(type: "rowversion", rowVersion: true, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CashCategories", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "CashEvents",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    CashBoxId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    SubjectType = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false),
                    SubjectId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Type = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false),
                    FromStatus = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: true),
                    ToStatus = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: true),
                    ReasonCode = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: true),
                    ReasonNote = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: true),
                    Changes = table.Column<string>(type: "nvarchar(max)", nullable: true),
                    Source = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false),
                    ClientCreatedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    CreatedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: false),
                    CreatedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    UpdatedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    UpdatedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    DeletedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    DeletedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    RowVersion = table.Column<byte[]>(type: "rowversion", rowVersion: true, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CashEvents", x => x.Id);
                    table.ForeignKey(
                        name: "FK_CashEvents_CashBoxes_CashBoxId",
                        column: x => x.CashBoxId,
                        principalTable: "CashBoxes",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "CashTransfers",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    CashBoxId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    SiteId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Kind = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false),
                    Number = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: false),
                    Amount = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                    Date = table.Column<DateOnly>(type: "date", nullable: false),
                    PaymentMode = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false),
                    Reference = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: true),
                    Note = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: true),
                    Status = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false),
                    ObservedByDirection = table.Column<bool>(type: "bit", nullable: false),
                    DisputeReasonCode = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: true),
                    DisputeNote = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: true),
                    ReceivedAmount = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: true),
                    DecidedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    DecidedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    CancelReason = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: true),
                    CancelledAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    CancelledBy = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    ClientId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    ClientCreatedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    CreatedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: false),
                    CreatedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    UpdatedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    UpdatedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    DeletedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    DeletedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    RowVersion = table.Column<byte[]>(type: "rowversion", rowVersion: true, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CashTransfers", x => x.Id);
                    table.CheckConstraint("CK_CashTransfers_Amount", "[Amount] > 0");
                    table.ForeignKey(
                        name: "FK_CashTransfers_CashBoxes_CashBoxId",
                        column: x => x.CashBoxId,
                        principalTable: "CashBoxes",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_CashTransfers_Sites_SiteId",
                        column: x => x.SiteId,
                        principalTable: "Sites",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "CashExpenses",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    CashBoxId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    SiteId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Number = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: false),
                    Amount = table.Column<decimal>(type: "decimal(18,2)", precision: 18, scale: 2, nullable: false),
                    Date = table.Column<DateOnly>(type: "date", nullable: false),
                    CategoryId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    TierId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    BeneficiaryName = table.Column<string>(type: "nvarchar(150)", maxLength: 150, nullable: true),
                    Note = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: true),
                    NoProofReasonCode = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: true),
                    Status = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: false),
                    IsOverdraft = table.Column<bool>(type: "bit", nullable: false),
                    PhotoCount = table.Column<int>(type: "int", nullable: false),
                    PendingPhotoCount = table.Column<int>(type: "int", nullable: false),
                    ReviewReasonCode = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: true),
                    ReviewNote = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: true),
                    ReviewedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    ReviewedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    HolderReply = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: true),
                    CancelReasonCode = table.Column<string>(type: "nvarchar(50)", maxLength: 50, nullable: true),
                    CancelNote = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: true),
                    CancelledAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    CancelledBy = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    MovedToExpenseId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    MovedFromExpenseId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    ClientId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    ClientCreatedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    CreatedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: false),
                    CreatedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    UpdatedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    UpdatedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    DeletedAt = table.Column<DateTimeOffset>(type: "datetimeoffset", nullable: true),
                    DeletedBy = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    RowVersion = table.Column<byte[]>(type: "rowversion", rowVersion: true, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CashExpenses", x => x.Id);
                    table.CheckConstraint("CK_CashExpenses_Amount", "[Amount] > 0");
                    table.ForeignKey(
                        name: "FK_CashExpenses_CashBoxes_CashBoxId",
                        column: x => x.CashBoxId,
                        principalTable: "CashBoxes",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_CashExpenses_CashCategories_CategoryId",
                        column: x => x.CategoryId,
                        principalTable: "CashCategories",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_CashExpenses_Sites_SiteId",
                        column: x => x.SiteId,
                        principalTable: "Sites",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_CashExpenses_Tiers_TierId",
                        column: x => x.TierId,
                        principalTable: "Tiers",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateIndex(
                name: "IX_Photos_CashExpenseId",
                table: "Photos",
                column: "CashExpenseId");

            migrationBuilder.AddCheckConstraint(
                name: "CK_Photos_OneLink",
                table: "Photos",
                sql: "([DeliveryId] IS NOT NULL AND [CashExpenseId] IS NULL) OR ([DeliveryId] IS NULL AND [CashExpenseId] IS NOT NULL)");

            migrationBuilder.CreateIndex(
                name: "IX_CashBoxes_ClientId",
                table: "CashBoxes",
                column: "ClientId");

            migrationBuilder.CreateIndex(
                name: "IX_CashBoxes_HolderUserId_SiteId",
                table: "CashBoxes",
                columns: new[] { "HolderUserId", "SiteId" },
                unique: true,
                filter: "[Status] = N'Open' AND [DeletedAt] IS NULL");

            migrationBuilder.CreateIndex(
                name: "IX_CashBoxes_HolderUserId_Status",
                table: "CashBoxes",
                columns: new[] { "HolderUserId", "Status" });

            migrationBuilder.CreateIndex(
                name: "IX_CashBoxes_RowVersion",
                table: "CashBoxes",
                column: "RowVersion");

            migrationBuilder.CreateIndex(
                name: "IX_CashBoxes_SiteId_ClientId",
                table: "CashBoxes",
                columns: new[] { "SiteId", "ClientId" },
                unique: true,
                filter: "[ClientId] IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "IX_CashBoxes_SiteId_Number",
                table: "CashBoxes",
                columns: new[] { "SiteId", "Number" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_CashBoxes_SiteId_RowVersion",
                table: "CashBoxes",
                columns: new[] { "SiteId", "RowVersion" });

            migrationBuilder.CreateIndex(
                name: "IX_CashCategories_NormalizedName",
                table: "CashCategories",
                column: "NormalizedName",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_CashCategories_SystemCode",
                table: "CashCategories",
                column: "SystemCode",
                unique: true,
                filter: "[SystemCode] IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "IX_CashEvents_CashBoxId",
                table: "CashEvents",
                column: "CashBoxId");

            migrationBuilder.CreateIndex(
                name: "IX_CashEvents_SubjectType_SubjectId",
                table: "CashEvents",
                columns: new[] { "SubjectType", "SubjectId" });

            migrationBuilder.CreateIndex(
                name: "IX_CashExpenses_CashBoxId_Date",
                table: "CashExpenses",
                columns: new[] { "CashBoxId", "Date" });

            migrationBuilder.CreateIndex(
                name: "IX_CashExpenses_CategoryId",
                table: "CashExpenses",
                column: "CategoryId");

            migrationBuilder.CreateIndex(
                name: "IX_CashExpenses_ClientId",
                table: "CashExpenses",
                column: "ClientId");

            migrationBuilder.CreateIndex(
                name: "IX_CashExpenses_RowVersion",
                table: "CashExpenses",
                column: "RowVersion");

            migrationBuilder.CreateIndex(
                name: "IX_CashExpenses_SiteId_ClientId",
                table: "CashExpenses",
                columns: new[] { "SiteId", "ClientId" },
                unique: true,
                filter: "[ClientId] IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "IX_CashExpenses_SiteId_Number",
                table: "CashExpenses",
                columns: new[] { "SiteId", "Number" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_CashExpenses_SiteId_RowVersion",
                table: "CashExpenses",
                columns: new[] { "SiteId", "RowVersion" });

            migrationBuilder.CreateIndex(
                name: "IX_CashExpenses_Status_Date",
                table: "CashExpenses",
                columns: new[] { "Status", "Date" });

            migrationBuilder.CreateIndex(
                name: "IX_CashExpenses_TierId_Date",
                table: "CashExpenses",
                columns: new[] { "TierId", "Date" });

            migrationBuilder.CreateIndex(
                name: "IX_CashTransfers_CashBoxId_Status",
                table: "CashTransfers",
                columns: new[] { "CashBoxId", "Status" });

            migrationBuilder.CreateIndex(
                name: "IX_CashTransfers_ClientId",
                table: "CashTransfers",
                column: "ClientId");

            migrationBuilder.CreateIndex(
                name: "IX_CashTransfers_RowVersion",
                table: "CashTransfers",
                column: "RowVersion");

            migrationBuilder.CreateIndex(
                name: "IX_CashTransfers_SiteId_ClientId",
                table: "CashTransfers",
                columns: new[] { "SiteId", "ClientId" },
                unique: true,
                filter: "[ClientId] IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "IX_CashTransfers_SiteId_Number",
                table: "CashTransfers",
                columns: new[] { "SiteId", "Number" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_CashTransfers_SiteId_RowVersion",
                table: "CashTransfers",
                columns: new[] { "SiteId", "RowVersion" });

            migrationBuilder.AddForeignKey(
                name: "FK_Photos_CashExpenses_CashExpenseId",
                table: "Photos",
                column: "CashExpenseId",
                principalTable: "CashExpenses",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);

            // Compteurs de la caisse des chantiers existants (les nouveaux les recoivent a leur creation). Prefixes ecrits en dur : une
            // migration est figee. Idempotent : un compteur existant n'est jamais touche.
            migrationBuilder.Sql(@"
INSERT INTO [SiteCounters] ([SiteId], [Prefix], [LastValue])
SELECT s.[Id], p.[Prefix], 0
FROM [Sites] AS s
CROSS JOIN (VALUES (N'CAI'), (N'ALM'), (N'DEC'), (N'RET'), (N'ARR')) AS p([Prefix])
WHERE NOT EXISTS (SELECT 1 FROM [SiteCounters] AS c WHERE c.[SiteId] = s.[Id] AND c.[Prefix] = p.[Prefix]);");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // Jamais de suppression silencieuse : le retour arriere est refuse des qu'une caisse ou un justificatif existe (lignes retirees
            // comprises). Sauvegarder puis traiter ces donnees a la main avant de revenir en arriere. Les compteurs restent.
            migrationBuilder.Sql(@"
IF EXISTS (SELECT 1 FROM [Photos] WHERE [CashExpenseId] IS NOT NULL)
    THROW 51000, N'Retour arrière refusé : des photos de dépense de caisse existent. Aucune donnée n''a été supprimée.', 1;
IF EXISTS (SELECT 1 FROM [CashBoxes])
    THROW 51000, N'Retour arrière refusé : des caisses existent. Aucune donnée n''a été supprimée.', 1;");

            migrationBuilder.DropForeignKey(
                name: "FK_Photos_CashExpenses_CashExpenseId",
                table: "Photos");

            migrationBuilder.DropTable(
                name: "CashEvents");

            migrationBuilder.DropTable(
                name: "CashExpenses");

            migrationBuilder.DropTable(
                name: "CashTransfers");

            migrationBuilder.DropTable(
                name: "CashCategories");

            migrationBuilder.DropTable(
                name: "CashBoxes");

            migrationBuilder.DropIndex(
                name: "IX_Photos_CashExpenseId",
                table: "Photos");

            migrationBuilder.DropCheckConstraint(
                name: "CK_Photos_OneLink",
                table: "Photos");

            migrationBuilder.DropColumn(
                name: "CashExpenseId",
                table: "Photos");

            migrationBuilder.AlterColumn<Guid>(
                name: "DeliveryId",
                table: "Photos",
                type: "uniqueidentifier",
                nullable: false,
                defaultValue: new Guid("00000000-0000-0000-0000-000000000000"),
                oldClrType: typeof(Guid),
                oldType: "uniqueidentifier",
                oldNullable: true);
        }
    }
}
