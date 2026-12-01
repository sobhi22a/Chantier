using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Chantier.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddPurchaseOrders : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<Guid>(
                name: "PurchaseOrderId",
                table: "MaterialOrders",
                type: "uniqueidentifier",
                nullable: true);

            migrationBuilder.CreateTable(
                name: "PurchaseOrders",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    SiteId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Number = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: false),
                    ClientId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    SupplierId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    OrderDate = table.Column<DateOnly>(type: "date", nullable: false),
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
                    table.PrimaryKey("PK_PurchaseOrders", x => x.Id);
                    table.ForeignKey(
                        name: "FK_PurchaseOrders_Sites_SiteId",
                        column: x => x.SiteId,
                        principalTable: "Sites",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_PurchaseOrders_Suppliers_SupplierId",
                        column: x => x.SupplierId,
                        principalTable: "Suppliers",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateIndex(
                name: "IX_MaterialOrders_PurchaseOrderId",
                table: "MaterialOrders",
                column: "PurchaseOrderId");

            migrationBuilder.CreateIndex(
                name: "IX_PurchaseOrders_RowVersion",
                table: "PurchaseOrders",
                column: "RowVersion");

            migrationBuilder.CreateIndex(
                name: "IX_PurchaseOrders_SiteId_ClientId",
                table: "PurchaseOrders",
                columns: new[] { "SiteId", "ClientId" },
                unique: true,
                filter: "[ClientId] IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "IX_PurchaseOrders_SiteId_Number",
                table: "PurchaseOrders",
                columns: new[] { "SiteId", "Number" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_PurchaseOrders_SiteId_RowVersion",
                table: "PurchaseOrders",
                columns: new[] { "SiteId", "RowVersion" });

            migrationBuilder.CreateIndex(
                name: "IX_PurchaseOrders_SupplierId",
                table: "PurchaseOrders",
                column: "SupplierId");

            migrationBuilder.AddForeignKey(
                name: "FK_MaterialOrders_PurchaseOrders_PurchaseOrderId",
                table: "MaterialOrders",
                column: "PurchaseOrderId",
                principalTable: "PurchaseOrders",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);

            // Compteur BC des chantiers existants (les nouveaux le recoivent a leur creation). Prefixe ecrit en dur : une migration est figee.
            // Idempotent : un compteur existant n'est jamais touche. Les commandes deja saisies restent sans bon (ADR 0018).
            migrationBuilder.Sql(@"
INSERT INTO [SiteCounters] ([SiteId], [Prefix], [LastValue])
SELECT s.[Id], N'BC', 0
FROM [Sites] AS s
WHERE NOT EXISTS (SELECT 1 FROM [SiteCounters] AS c WHERE c.[SiteId] = s.[Id] AND c.[Prefix] = N'BC');");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // Les compteurs BC restent : les supprimer effacerait des numeros deja attribues.
            migrationBuilder.DropForeignKey(
                name: "FK_MaterialOrders_PurchaseOrders_PurchaseOrderId",
                table: "MaterialOrders");

            migrationBuilder.DropTable(
                name: "PurchaseOrders");

            migrationBuilder.DropIndex(
                name: "IX_MaterialOrders_PurchaseOrderId",
                table: "MaterialOrders");

            migrationBuilder.DropColumn(
                name: "PurchaseOrderId",
                table: "MaterialOrders");
        }
    }
}
