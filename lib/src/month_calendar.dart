// A month grid for looking back over what the person noted and filling in a day
// that was missed. Every app that takes the person's input has one (see
// UI_RULES.md, "Calendars"). A day with something on it carries a dot; a day
// with nothing is left blank, never marked as missed. Days still to come cannot
// be tapped. The month and year change through [MonthYearTitle], and the arrows
// step one month at a time.

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'app_colors.dart';
import 'month_picker.dart';

const _weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

class MonthCalendar extends StatefulWidget {
  const MonthCalendar({
    super.key,
    required this.today,
    required this.marked,
    required this.onDay,
    this.earliest,
    this.month,
    this.onMonth,
  });

  /// The current day; nothing after it can be tapped.
  final DateTime today;

  /// Whether a day has something noted on it.
  final bool Function(DateTime day) marked;

  /// A tap on a day that is not in the future.
  final ValueChanged<DateTime> onDay;

  /// The first month it reaches; [kCalendarEarliestMonth] if null.
  final DateTime? earliest;

  /// The month it opens on; the current one if null.
  final DateTime? month;

  /// Told when another month is opened.
  final ValueChanged<DateTime>? onMonth;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  late DateTime _month = DateTime(
    (widget.month ?? widget.today).year,
    (widget.month ?? widget.today).month,
  );

  DateTime get _first => widget.earliest ?? kCalendarEarliestMonth;
  DateTime get _last => DateTime(widget.today.year, widget.today.month);

  bool get _canBack => _month.isAfter(DateTime(_first.year, _first.month));
  bool get _canForward => _month.isBefore(_last);

  void _step(int by) => _show(DateTime(_month.year, _month.month + by));

  void _show(DateTime m) {
    setState(() => _month = m);
    widget.onMonth?.call(m);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lead = DateTime(_month.year, _month.month, 1).weekday - 1; // Monday 0
    final length = DateTime(_month.year, _month.month + 1, 0).day;
    final rows = ((lead + length) / 7).ceil();
    final today = DateTime(
      widget.today.year,
      widget.today.month,
      widget.today.day,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Previous month',
              onPressed: _canBack ? () => _step(-1) : null,
              icon: Icon(PhosphorIconsThin.caretLeft, color: colors.textMuted),
            ),
            Expanded(
              child: Center(
                child: MonthYearTitle(
                  month: _month,
                  earliest: _first,
                  latest: _last,
                  onPicked: _show,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Next month',
              onPressed: _canForward ? () => _step(1) : null,
              icon: Icon(PhosphorIconsThin.caretRight, color: colors.textMuted),
            ),
          ],
        ),
        Row(
          children: [
            for (final w in _weekdays)
              Expanded(
                child: Center(
                  child: Text(
                    w,
                    style: TextStyle(fontSize: 11.5, color: colors.textMuted),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var r = 0; r < rows; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(
                  child: _cell(colors, r * 7 + c - lead + 1, length, today),
                ),
            ],
          ),
      ],
    );
  }

  Widget _cell(AppColors colors, int n, int length, DateTime today) {
    if (n < 1 || n > length) return const SizedBox(height: 44);
    final day = DateTime(_month.year, _month.month, n);
    final future = day.isAfter(today);
    final isToday = day == today;
    final marked = !future && widget.marked(day);
    return Semantics(
      button: !future,
      label: '${_month.month}/$n${marked ? ', noted' : ''}',
      excludeSemantics: true,
      child: InkWell(
        onTap: future ? null : () => widget.onDay(day),
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: 44,
          child: Center(
            child: Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: marked ? colors.accentDim : null,
                border: isToday
                    ? Border.all(color: colors.accent, width: 1.3)
                    : null,
              ),
              child: Text(
                '$n',
                // two figures stay on one line with very large text
                softWrap: false,
                overflow: TextOverflow.visible,
                style: TextStyle(
                  fontSize: 14,
                  color: future
                      ? colors.textMuted.withValues(alpha: 0.4)
                      : marked
                      ? colors.accentText
                      : colors.textSecondary,
                  fontWeight: marked ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
