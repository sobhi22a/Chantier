using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Chantier.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddRequestGroups : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // La colonne nait facultative : les demandes existantes sont rattachees avant qu'elle devienne obligatoire (ADR 0019).
            migrationBuilder.AddColumn<Guid>(
                name: "GroupId",
                table: "MaterialRequests",
                type: "uniqueidentifier",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "LineNumber",
                table: "MaterialRequests",
                type: "int",
                nullable: false,
                defaultValue: 1);

            migrationBuilder.CreateTable(
                name: "RequestGroups",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    SiteId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    Number = table.Column<string>(type: "nvarchar(20)", maxLength: 20, nullable: false),
                    ClientId = table.Column<Guid>(type: "uniqueidentifier", nullable: true),
                    Note = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: true),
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
                    table.PrimaryKey("PK_RequestGroups", x => x.Id);
                    table.ForeignKey(
                        name: "FK_RequestGroups_Sites_SiteId",
                        column: x => x.SiteId,
                        principalTable: "Sites",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            // Chaque demande existante recoit un en-tete d'une ligne, de meme identifiant et de meme numero. La mise a jour des lignes
            // avance leur version : les telephones les rechargent. EXEC : la colonne ajoutee plus haut n'existe pas encore a la compilation du script.
            migrationBuilder.Sql(@"
EXEC(N'
INSERT INTO [RequestGroups] ([Id], [SiteId], [Number], [ClientId], [Note], [CreatedAt], [CreatedBy], [UpdatedAt], [UpdatedBy], [DeletedAt], [DeletedBy])
SELECT r.[Id], r.[SiteId], r.[Number], NULL, NULL, r.[CreatedAt], r.[CreatedBy], NULL, NULL, r.[DeletedAt], r.[DeletedBy]
FROM [MaterialRequests] AS r
WHERE r.[GroupId] IS NULL AND NOT EXISTS (SELECT 1 FROM [RequestGroups] AS g WHERE g.[Id] = r.[Id]);

UPDATE [MaterialRequests] SET [GroupId] = [Id] WHERE [GroupId] IS NULL;
');");

            migrationBuilder.AlterColumn<Guid>(
                name: "GroupId",
                table: "MaterialRequests",
                type: "uniqueidentifier",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uniqueidentifier",
                oldNullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_MaterialRequests_GroupId_LineNumber",
                table: "MaterialRequests",
                columns: new[] { "GroupId", "LineNumber" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_RequestGroups_RowVersion",
                table: "RequestGroups",
                column: "RowVersion");

            migrationBuilder.CreateIndex(
                name: "IX_RequestGroups_SiteId_ClientId",
                table: "RequestGroups",
                columns: new[] { "SiteId", "ClientId" },
                unique: true,
                filter: "[ClientId] IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "IX_RequestGroups_SiteId_Number",
                table: "RequestGroups",
                columns: new[] { "SiteId", "Number" },
                unique: true,
                filter: "[DeletedAt] IS NULL");

            migrationBuilder.CreateIndex(
                name: "IX_RequestGroups_SiteId_RowVersion",
                table: "RequestGroups",
                columns: new[] { "SiteId", "RowVersion" });

            migrationBuilder.AddForeignKey(
                name: "FK_MaterialRequests_RequestGroups_GroupId",
                table: "MaterialRequests",
                column: "GroupId",
                principalTable: "RequestGroups",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_MaterialRequests_RequestGroups_GroupId",
                table: "MaterialRequests");

            migrationBuilder.DropTable(
                name: "RequestGroups");

            migrationBuilder.DropIndex(
                name: "IX_MaterialRequests_GroupId_LineNumber",
                table: "MaterialRequests");

            migrationBuilder.DropColumn(
                name: "GroupId",
                table: "MaterialRequests");

            migrationBuilder.DropColumn(
                name: "LineNumber",
                table: "MaterialRequests");
        }
    }
}
