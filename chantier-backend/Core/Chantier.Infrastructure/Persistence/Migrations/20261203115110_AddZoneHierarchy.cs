using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Chantier.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddZoneHierarchy : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Zones_SiteId_Block_Elevation_RoomType_RoomNumber_RoomLabel",
                table: "Zones");

            migrationBuilder.AddColumn<Guid>(
                name: "ParentId",
                table: "Zones",
                type: "uniqueidentifier",
                nullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_Zones_ParentId",
                table: "Zones",
                column: "ParentId");

            migrationBuilder.CreateIndex(
                name: "IX_Zones_SiteId_ParentId_Block_Elevation_RoomType_RoomNumber_RoomLabel",
                table: "Zones",
                columns: new[] { "SiteId", "ParentId", "Block", "Elevation", "RoomType", "RoomNumber", "RoomLabel" },
                unique: true,
                filter: "[DeletedAt] IS NULL AND [ArchivedAt] IS NULL");

            migrationBuilder.AddForeignKey(
                name: "FK_Zones_Zones_ParentId",
                table: "Zones",
                column: "ParentId",
                principalTable: "Zones",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Zones_Zones_ParentId",
                table: "Zones");

            migrationBuilder.DropIndex(
                name: "IX_Zones_ParentId",
                table: "Zones");

            migrationBuilder.DropIndex(
                name: "IX_Zones_SiteId_ParentId_Block_Elevation_RoomType_RoomNumber_RoomLabel",
                table: "Zones");

            migrationBuilder.DropColumn(
                name: "ParentId",
                table: "Zones");

            migrationBuilder.CreateIndex(
                name: "IX_Zones_SiteId_Block_Elevation_RoomType_RoomNumber_RoomLabel",
                table: "Zones",
                columns: new[] { "SiteId", "Block", "Elevation", "RoomType", "RoomNumber", "RoomLabel" },
                unique: true,
                filter: "[DeletedAt] IS NULL AND [ArchivedAt] IS NULL");
        }
    }
}
