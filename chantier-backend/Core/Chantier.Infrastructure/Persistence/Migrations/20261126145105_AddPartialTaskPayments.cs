using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Chantier.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddPartialTaskPayments : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_PayslipLines_TaskId",
                table: "PayslipLines");

            migrationBuilder.AddColumn<int>(
                name: "PaidPercent",
                table: "WorkTasks",
                type: "int",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.AddColumn<int>(
                name: "Percent",
                table: "PayslipLines",
                type: "int",
                nullable: false,
                defaultValue: 100);

            migrationBuilder.AddColumn<int>(
                name: "Progress",
                table: "PayslipLines",
                type: "int",
                nullable: false,
                defaultValue: 100);

            // Les lignes existantes payaient la tache en entier (defaut 100) ; les fiches payees l'ont donc reglee.
            migrationBuilder.Sql(
                """
                UPDATE task SET task.[PaidPercent] = 100
                FROM [WorkTasks] AS task
                WHERE EXISTS (
                    SELECT 1 FROM [PayslipLines] AS line
                    INNER JOIN [Payslips] AS slip ON slip.[Id] = line.[PayslipId]
                    WHERE line.[TaskId] = task.[Id] AND slip.[PaidOn] IS NOT NULL AND slip.[DeletedAt] IS NULL);
                """);

            migrationBuilder.CreateIndex(
                name: "IX_PayslipLines_TaskId_PayslipId",
                table: "PayslipLines",
                columns: new[] { "TaskId", "PayslipId" },
                unique: true);

            migrationBuilder.AddCheckConstraint(
                name: "CK_PayslipLines_Percent",
                table: "PayslipLines",
                sql: "[Percent] BETWEEN 1 AND 100");

            migrationBuilder.AddCheckConstraint(
                name: "CK_PayslipLines_Progress",
                table: "PayslipLines",
                sql: "[Progress] BETWEEN 0 AND 100");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_PayslipLines_TaskId_PayslipId",
                table: "PayslipLines");

            migrationBuilder.DropCheckConstraint(
                name: "CK_PayslipLines_Percent",
                table: "PayslipLines");

            migrationBuilder.DropCheckConstraint(
                name: "CK_PayslipLines_Progress",
                table: "PayslipLines");

            migrationBuilder.DropColumn(
                name: "PaidPercent",
                table: "WorkTasks");

            migrationBuilder.DropColumn(
                name: "Percent",
                table: "PayslipLines");

            migrationBuilder.DropColumn(
                name: "Progress",
                table: "PayslipLines");

            migrationBuilder.CreateIndex(
                name: "IX_PayslipLines_TaskId",
                table: "PayslipLines",
                column: "TaskId",
                unique: true);
        }
    }
}
