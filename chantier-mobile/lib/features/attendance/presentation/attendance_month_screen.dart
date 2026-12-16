import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/attendance/data/attendance_repository.dart';
import 'package:chantier_mobile/features/attendance/domain/attendance_models.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Recapitulatif du pointage d'un mois, **par ouvrier** (comme le web) : totaux du chantier, puis
/// pour chaque personne ses absences, demi-journees et retards avec la date et le motif.
/// Hors ligne : seuls le mois en cours et le precedent sont sur le telephone (ADR 0027).
class AttendanceMonthScreen extends StatefulWidget {
  const AttendanceMonthScreen({
    required this.repository,
    required this.userId,
    required this.siteId,
    required this.initialMonth,
    super.key,
  });

  final AttendanceRepository repository;
  final String userId;
  final String siteId;

  /// Un jour du mois affiche en premier.
  final DateTime initialMonth;

  @override
  State<AttendanceMonthScreen> createState() => _AttendanceMonthScreenState();
}

class _AttendanceMonthScreenState extends State<AttendanceMonthScreen> {
  late DateTime _month;
  late final Stream<List<AttendancePerson>> _people;
  late Stream<Map<(String, DateTime), AttendanceMark>> _marks;

  AttendanceRepository get _repository => widget.repository;

  DateTime get _firstMonth =>
      DateTime.utc(_repository.firstDay.year, _repository.firstDay.month);
  DateTime get _lastMonth =>
      DateTime.utc(_repository.today.year, _repository.today.month);

  @override
  void initState() {
    super.initState();
    _month = _clamp(
      DateTime.utc(widget.initialMonth.year, widget.initialMonth.month),
    );
    _people = _repository.watchPeople(widget.siteId);
    _marks = _watchMonth();
  }

  DateTime _clamp(DateTime month) {
    if (month.isAfter(_lastMonth)) return _lastMonth;
    if (month.isBefore(_firstMonth)) return _firstMonth;
    return month;
  }

  Stream<Map<(String, DateTime), AttendanceMark>> _watchMonth() =>
      _repository.watchMarks(
        widget.userId,
        _month,
        DateTime.utc(_month.year, _month.month + 1, 0),
      );

  void _shift(int months) => setState(() {
    _month = _clamp(DateTime.utc(_month.year, _month.month + months));
    _marks = _watchMonth();
  });

  String get _monthLabel =>
      '${_month.month.toString().padLeft(2, '0')}/${_month.year}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.attendanceMonthTitle)),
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
                  final persons = people.data!;
                  final recap = _recap(persons, marks.data!);
                  final totals = [
                    for (final line in recap) ...line.days.map((d) => d.type),
                  ];
                  return ListView(
                    padding: const EdgeInsets.all(AppSizes.screenPadding),
                    children: [
                      Row(
                        children: [
                          IconButton.outlined(
                            tooltip: l10n.attendancePreviousMonth,
                            onPressed: _month.isAfter(_firstMonth)
                                ? () => _shift(-1)
                                : null,
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Expanded(
                            child: Text(
                              Formatters.isolateLtr(_monthLabel),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          IconButton.outlined(
                            tooltip: l10n.attendanceNextMonth,
                            onPressed: _month.isBefore(_lastMonth)
                                ? () => _shift(1)
                                : null,
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.attendanceDaySummary(
                          _count(totals, AttendanceKind.absent),
                          _count(totals, AttendanceKind.halfDay),
                          _count(totals, AttendanceKind.late),
                        ),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      if (persons.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l10n.attendanceEmpty,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge,
                          ),
                        )
                      else if (totals.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l10n.attendanceMonthNoMarks,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                      for (final line in recap)
                        _PersonRecap(
                          key: ValueKey(line.person.tierId),
                          line: line,
                        ),
                    ],
                  );
                },
              ),
        ),
      ),
    );
  }

  /// Une ligne par personne ayant au moins un signalement, les plus touchees d'abord.
  List<_RecapLine> _recap(
    List<AttendancePerson> people,
    Map<(String, DateTime), AttendanceMark> marks,
  ) {
    final lines = <_RecapLine>[];
    for (final person in people) {
      final days = <_RecapDay>[
        for (final entry in marks.entries)
          if (entry.key.$1 == person.tierId && entry.value.value.type != null)
            _RecapDay(
              date: entry.key.$2,
              type: entry.value.value.type!,
              note: entry.value.value.note,
              waiting: entry.value.waiting,
            ),
      ]..sort((a, b) => a.date.compareTo(b.date));
      if (days.isNotEmpty) lines.add(_RecapLine(person, days));
    }
    return lines..sort((a, b) {
      final byCount = b.days.length.compareTo(a.days.length);
      return byCount != 0
          ? byCount
          : a.person.fullName.toLowerCase().compareTo(
              b.person.fullName.toLowerCase(),
            );
    });
  }
}

String _count(List<AttendanceKind> kinds, AttendanceKind type) =>
    kinds.where((kind) => kind == type).length.toString();

String _typeLabel(AppLocalizations l10n, AttendanceKind type) => switch (type) {
  AttendanceKind.absent => l10n.attendanceAbsent,
  AttendanceKind.halfDay => l10n.attendanceHalfDay,
  AttendanceKind.late => l10n.attendanceLate,
};

class _RecapDay {
  const _RecapDay({
    required this.date,
    required this.type,
    required this.waiting,
    this.note,
  });

  final DateTime date;
  final AttendanceKind type;
  final String? note;
  final bool waiting;
}

class _RecapLine {
  const _RecapLine(this.person, this.days);

  final AttendancePerson person;
  final List<_RecapDay> days;
}

class _PersonRecap extends StatelessWidget {
  const _PersonRecap({required this.line, super.key});

  final _RecapLine line;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final kinds = [for (final day in line.days) day.type];
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Formatters.isolateName(line.person.fullName),
              style: theme.textTheme.titleMedium,
            ),
            Text(
              l10n.attendanceDaySummary(
                _count(kinds, AttendanceKind.absent),
                _count(kinds, AttendanceKind.halfDay),
                _count(kinds, AttendanceKind.late),
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            for (final day in line.days)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Formatters.isolateLtr(Formatters.date(day.date)),
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        [
                          _typeLabel(l10n, day.type),
                          if (day.note != null) day.note!,
                          if (day.waiting) l10n.pendingStatusPending,
                        ].join(' · '),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: day.type == AttendanceKind.absent
                              ? AppColors.error
                              : AppColors.warning,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
