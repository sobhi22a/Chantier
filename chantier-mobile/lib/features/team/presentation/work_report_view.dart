import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/widgets/ltr_text.dart';
import 'package:chantier_mobile/core/widgets/phone_call_button.dart';
import 'package:chantier_mobile/features/materials/data/supplier_contact.dart';
import 'package:chantier_mobile/features/team/presentation/tasks_cubit.dart';
import 'package:chantier_mobile/features/team/presentation/team_format.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// « Travail par ouvrier » : ce que chacun a termine, par metier et par unite, pour un mois ou
/// tout le chantier. Les totaux viennent du serveur (jamais d'unites differentes additionnees).
class WorkReportView extends StatelessWidget {
  const WorkReportView({required this.dialer, super.key});

  final PhoneDialer dialer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = context.watch<WorkReportCubit>().state;
    final report = state.report;
    final phones = {
      for (final worker in context.watch<TasksCubit>().state.workers)
        if ((worker.phone ?? '').trim().isNotEmpty)
          worker.tierId: worker.phone!,
    };
    return RefreshIndicator(
      onRefresh: () => context.read<WorkReportCubit>().load(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSizes.screenPadding),
        children: [
          _PeriodBar(month: state.month),
          const SizedBox(height: 4),
          Text(l10n.reportHelp, style: theme.textTheme.bodySmall),
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                state.error is NetworkApiException ||
                        state.error is TimeoutApiException
                    ? l10n.taskOnlineOnly
                    : apiErrorMessage(l10n, state.error!),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.warning,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          if (state.loading && report == null)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (report != null && report.workers.isEmpty && !state.loading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                l10n.reportEmpty,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          if (report != null && report.workers.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              color: AppColors.surfaceContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.reportTotal, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 4),
                    _Totals(totals: report.totals),
                  ],
                ),
              ),
            ),
            for (final worker in report.workers)
              _WorkerReport(
                key: ValueKey(worker.tierId),
                worker: worker,
                phone: phones[worker.tierId],
                dialer: dialer,
              ),
          ],
        ],
      ),
    );
  }
}

/// « Tout le chantier » ou un mois, avec « < » et « > » pour en changer.
class _PeriodBar extends StatelessWidget {
  const _PeriodBar({required this.month});

  final String? month;

  static String _format(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}';

  static DateTime _parse(String month) {
    final parts = month.split('-');
    return DateTime(int.parse(parts[0]), int.parse(parts[1]));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<WorkReportCubit>();
    final current = month == null ? null : _parse(month!);
    final now = DateTime.now();
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ChoiceChip(
          label: Text(l10n.reportAllSite),
          selected: month == null,
          onSelected: (_) => cubit.setMonth(null),
        ),
        ChoiceChip(
          label: Text(l10n.reportMonth),
          selected: month != null,
          onSelected: (_) =>
              cubit.setMonth(_format(DateTime(now.year, now.month))),
        ),
        if (current != null) ...[
          IconButton.outlined(
            tooltip: '<',
            icon: const Icon(Icons.chevron_left),
            onPressed: () => cubit.setMonth(
              _format(DateTime(current.year, current.month - 1)),
            ),
          ),
          LtrText(
            monthText(month!),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          IconButton.outlined(
            tooltip: '>',
            icon: const Icon(Icons.chevron_right),
            onPressed: () => cubit.setMonth(
              _format(DateTime(current.year, current.month + 1)),
            ),
          ),
        ],
      ],
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals({required this.totals});

  final List<Quantity> totals;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        for (final total in totals)
          Text(
            quantityText(l10n, total.value, total.unit),
            style: Theme.of(context).textTheme.titleMedium,
          ),
      ],
    );
  }
}

class _WorkerReport extends StatelessWidget {
  const _WorkerReport({
    required this.worker,
    required this.phone,
    required this.dialer,
    super.key,
  });

  final WorkReportWorker worker;
  final String? phone;
  final PhoneDialer dialer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return Card(
      margin: const EdgeInsets.only(top: 12),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          leading: const Icon(Icons.engineering, size: 28),
          title: Text(
            Formatters.isolateName(worker.fullName),
            style: theme.textTheme.titleSmall,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.reportTaskZoneCount(worker.taskCount, worker.zoneCount),
              ),
              _Totals(totals: worker.totals),
            ],
          ),
          children: [
            if (phone != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: PhoneCallButton(
                  phone: phone!,
                  name: worker.fullName,
                  dialer: dialer,
                ),
              ),
            for (final line in worker.lines)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  tradeName(language, line.tradeNameFr, line.tradeNameAr),
                ),
                subtitle: Text(
                  l10n.reportAccepted(
                    quantityText(
                      l10n,
                      line.acceptedQuantity.value,
                      line.acceptedQuantity.unit,
                    ),
                  ),
                ),
                trailing: Text(
                  quantityText(l10n, line.quantity.value, line.quantity.unit),
                  style: theme.textTheme.titleSmall,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
