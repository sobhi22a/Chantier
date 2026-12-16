import 'dart:async';

import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/attendance/data/attendance_repository.dart';
import 'package:chantier_mobile/features/attendance/domain/attendance_models.dart';
import 'package:chantier_mobile/features/attendance/presentation/attendance_month_screen.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Pointage d'un chantier (ADR 0027) : **un appui par personne**, hors ligne. Seules les absences,
/// demi-journees et retards sont enregistres ; « Present » retire le signalement.
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({
    required this.repository,
    required this.userId,
    required this.siteId,
    this.initialDate,
    super.key,
  });

  final AttendanceRepository repository;
  final String userId;
  final String siteId;
  final DateTime? initialDate;

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late DateTime _date;
  late Stream<List<AttendancePerson>> _people;
  late Stream<Map<(String, DateTime), AttendanceMark>> _marks;

  AttendanceRepository get _repository => widget.repository;

  @override
  void initState() {
    super.initState();
    _date = _clamp(widget.initialDate ?? _repository.today);
    _people = _repository.watchPeople(widget.siteId);
    _marks = _watchMonth();
    unawaited(_repository.purgeOld());
  }

  DateTime _clamp(DateTime date) {
    if (date.isAfter(_repository.today)) return _repository.today;
    if (date.isBefore(_repository.firstDay)) return _repository.firstDay;
    return date;
  }

  /// Tout le mois de la date choisie : le jour affiche et le cumul du mois.
  Stream<Map<(String, DateTime), AttendanceMark>> _watchMonth() =>
      _repository.watchMarks(
        widget.userId,
        DateTime.utc(_date.year, _date.month),
        DateTime.utc(_date.year, _date.month + 1, 0),
      );

  void _show(DateTime date) {
    final next = _clamp(date);
    final otherMonth = next.month != _date.month || next.year != _date.year;
    setState(() {
      _date = next;
      if (otherMonth) _marks = _watchMonth();
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_date.year, _date.month, _date.day),
      firstDate: DateTime(
        _repository.firstDay.year,
        _repository.firstDay.month,
      ),
      lastDate: DateTime(
        _repository.today.year,
        _repository.today.month,
        _repository.today.day,
      ),
    );
    if (picked != null && mounted) {
      _show(DateTime.utc(picked.year, picked.month, picked.day));
    }
  }

  Future<void> _record(AttendancePerson person, AttendanceValue value) async {
    final l10n = AppLocalizations.of(context);
    final date = _date;
    unawaited(HapticFeedback.selectionClick());
    await _repository.record(
      userId: widget.userId,
      siteId: widget.siteId,
      tierId: person.tierId,
      date: date,
      value: value,
      label: [
        person.fullName,
        Formatters.date(date),
        _typeLabel(l10n, value.type),
      ].join(' · '),
    );
  }

  Future<void> _editNote(AttendancePerson person, AttendanceMark mark) async {
    final l10n = AppLocalizations.of(context);
    var text = mark.value.note ?? '';
    final note = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.attendanceNoteTitle),
        content: TextFormField(
          initialValue: text,
          autofocus: true,
          maxLength: 200,
          maxLines: 3,
          minLines: 1,
          onChanged: (value) => text = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(text),
            child: Text(l10n.actionConfirm),
          ),
        ],
      ),
    );
    if (note != null && mounted) {
      await _record(person, AttendanceValue(mark.value.type, note));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.attendanceTitle),
        actions: [
          IconButton(
            key: const Key('attendance-month'),
            tooltip: l10n.attendanceMonthTitle,
            icon: const Icon(Icons.calendar_month),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AttendanceMonthScreen(
                  repository: _repository,
                  userId: widget.userId,
                  siteId: widget.siteId,
                  initialMonth: _date,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<List<AttendancePerson>>(
          stream: _people,
          builder: (context, people) =>
              StreamBuilder<Map<(String, DateTime), AttendanceMark>>(
                stream: _marks,
                builder: (context, marks) {
                  if (!people.hasData || !marks.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return _list(context, people.data!, marks.data!);
                },
              ),
        ),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    List<AttendancePerson> people,
    Map<(String, DateTime), AttendanceMark> marks,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ids = {for (final person in people) person.tierId};
    final day = [
      for (final entry in marks.entries)
        if (entry.key.$2 == _date && ids.contains(entry.key.$1)) entry.value,
    ];
    final date = Formatters.isolateLtr(Formatters.date(_date));

    return ListView.builder(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      itemCount: people.isEmpty ? 2 : people.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton.outlined(
                    key: const Key('attendance-previous'),
                    tooltip: l10n.attendancePreviousDay,
                    onPressed: _date.isAfter(_repository.firstDay)
                        ? () => _show(_date.subtract(const Duration(days: 1)))
                        : null,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: _pickDate,
                      child: Text(
                        _date == _repository.today
                            ? l10n.attendanceToday(date)
                            : date,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ),
                  IconButton.outlined(
                    key: const Key('attendance-next'),
                    tooltip: l10n.attendanceNextDay,
                    onPressed: _date.isBefore(_repository.today)
                        ? () => _show(_date.add(const Duration(days: 1)))
                        : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                l10n.attendanceDaySummary(
                  _count(day, AttendanceKind.absent),
                  _count(day, AttendanceKind.halfDay),
                  _count(day, AttendanceKind.late),
                ),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
            ],
          );
        }
        if (people.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.attendanceEmpty,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          );
        }
        final person = people[index - 1];
        final mark =
            marks[(person.tierId, _date)] ??
            AttendanceMark(AttendanceValue(null));
        final month = [
          for (final entry in marks.entries)
            if (entry.key.$1 == person.tierId) entry.value,
        ];
        return Padding(
          key: ValueKey('attendance-${person.tierId}'),
          padding: const EdgeInsets.only(bottom: 12),
          child: _PersonCard(
            person: person,
            mark: mark,
            month: month,
            onSelect: (type) =>
                _record(person, AttendanceValue(type, mark.value.note)),
            onNote: () => _editNote(person, mark),
          ),
        );
      },
    );
  }
}

String _count(List<AttendanceMark> marks, AttendanceKind type) =>
    marks.where((mark) => mark.value.type == type).length.toString();

String _typeLabel(AppLocalizations l10n, AttendanceKind? type) =>
    switch (type) {
      null => l10n.attendancePresent,
      AttendanceKind.absent => l10n.attendanceAbsent,
      AttendanceKind.halfDay => l10n.attendanceHalfDay,
      AttendanceKind.late => l10n.attendanceLate,
    };

class _PersonCard extends StatelessWidget {
  const _PersonCard({
    required this.person,
    required this.mark,
    required this.month,
    required this.onSelect,
    required this.onNote,
  });

  final AttendancePerson person;
  final AttendanceMark mark;
  final List<AttendanceMark> month;
  final void Function(AttendanceKind? type) onSelect;
  final VoidCallback onNote;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final role = person.role;
    final trades = arabic && (person.tradesAr?.isNotEmpty ?? false)
        ? person.tradesAr
        : person.tradesFr;
    final detail = role != null ? roleLabel(l10n, role) : trades ?? '';
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: AppColors.onSurfaceVariant,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Formatters.isolateName(person.fullName),
              style: theme.textTheme.titleMedium,
            ),
            if (detail.isNotEmpty) Text(detail, style: muted),
            if (month.any((entry) => entry.value.type != null))
              Text(
                l10n.attendanceMonthSummary(
                  _count(month, AttendanceKind.absent),
                  _count(month, AttendanceKind.halfDay),
                  _count(month, AttendanceKind.late),
                ),
                style: muted,
              ),
            const SizedBox(height: 8),
            // Deux colonnes : de gros boutons, utilisables avec des gants a 320 dp.
            LayoutBuilder(
              builder: (context, constraints) {
                final width = (constraints.maxWidth - 8) / 2;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final type in const [null, ...AttendanceKind.values])
                      SizedBox(
                        width: width,
                        child: _Choice(
                          key: Key(
                            'mark-${person.tierId}-${type?.code ?? 'Present'}',
                          ),
                          label: _typeLabel(l10n, type),
                          color: switch (type) {
                            null => AppColors.success,
                            AttendanceKind.absent => AppColors.error,
                            AttendanceKind.halfDay ||
                            AttendanceKind.late => AppColors.warning,
                          },
                          selected: mark.value.type == type,
                          onPressed: () => onSelect(type),
                        ),
                      ),
                  ],
                );
              },
            ),
            if (mark.value.type != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: onNote,
                  icon: const Icon(Icons.edit_note),
                  label: Text(mark.value.note ?? l10n.attendanceNoteAdd),
                ),
              ),
            if (mark.recordedByName case final name?)
              Text(
                l10n.attendanceRecordedBy(Formatters.isolateName(name)),
                style: muted,
              ),
            if (mark.toCheck)
              _Flag(
                icon: Icons.error,
                color: AppColors.error,
                text: l10n.attendanceToCheck,
              )
            else if (mark.waiting)
              _Flag(
                icon: Icons.schedule,
                color: AppColors.primary,
                text: l10n.pendingStatusPending,
              ),
          ],
        ),
      ),
    );
  }
}

/// Choix exclusif : le choix retenu est plein, avec une coche (jamais la couleur seule).
class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.color,
    required this.selected,
    required this.onPressed,
    super.key,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final child = Text(label, textAlign: TextAlign.center);
    return Semantics(
      selected: selected,
      child: selected
          ? FilledButton.icon(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: color,
                foregroundColor: AppColors.onPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              icon: const Icon(Icons.check),
              label: child,
            )
          : OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: child,
            ),
    );
  }
}

class _Flag extends StatelessWidget {
  const _Flag({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}
