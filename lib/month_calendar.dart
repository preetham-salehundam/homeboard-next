import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'domain.dart';
import 'main.dart' show BoardColors;

/// Local calendar navigation only. The adjacent agenda owns create/edit actions.
class MonthCalendar extends StatelessWidget {
  final BoardData board;
  final DateTime selected, today;
  final ValueChanged<DateTime> onSelect;
  const MonthCalendar({
    super.key,
    required this.board,
    required this.selected,
    required this.today,
    required this.onSelect,
  });

  void shiftMonth(int delta) {
    final next = DateTime(selected.year, selected.month + delta, 1);
    final last = DateTime(next.year, next.month + 1, 0).day;
    onSelect(DateTime(next.year, next.month, math.min(selected.day, last)));
  }

  @override
  Widget build(BuildContext context) {
    final c = BoardColors.of(context);
    final first = DateTime(selected.year, selected.month, 1);
    final offset = first.weekday - 1;
    final count = DateTime(first.year, first.month + 1, 0).day;
    final rows = ((offset + count) / 7).ceil();
    return Container(
      key: const ValueKey('month-calendar'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                '${months[first.month - 1]} ${first.year}',
                key: const ValueKey('month-title'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Previous month',
                    onPressed: first.year == 2000 && first.month == 1
                        ? null
                        : () => shiftMonth(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    tooltip: 'Next month',
                    onPressed: first.year == 2100 && first.month == 12
                        ? null
                        : () => shiftMonth(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                  TextButton(
                    onPressed: () => onSelect(midnight(today)),
                    child: const Text('This month'),
                  ),
                ],
              ),
            ],
          ),
          Text(
            'Select a date for its complete agenda',
            style: TextStyle(fontSize: 14, color: c.muted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final day in weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      day.substring(0, 3),
                      style: TextStyle(
                        fontSize: 14,
                        color: c.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, size) {
                final height = math.max(
                  size.maxHeight,
                  rows * 70.0 + (rows - 1) * 6,
                );
                return SingleChildScrollView(
                  primary: false,
                  child: SizedBox(
                    height: height,
                    child: GridView.builder(
                      key: const ValueKey('month-grid'),
                      primary: false,
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: rows * 7,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        crossAxisSpacing: 6,
                        mainAxisSpacing: 6,
                        mainAxisExtent: (height - (rows - 1) * 6) / rows,
                      ),
                      itemBuilder: (context, index) {
                        // Calendar constructors avoid DST drift from adding 24-hour durations.
                        final day = DateTime(
                          first.year,
                          first.month,
                          1 - offset + index,
                        );
                        final active = dayKey(day) == dayKey(selected),
                            current = dayKey(day) == dayKey(today);
                        final inMonth = day.month == first.month;
                        final events = board.on(day);
                        final enabled = day.year >= 2000 && day.year <= 2100;
                        final label =
                            '${dayLabel(day)}, ${day.year}, ${events.length} ${events.length == 1 ? 'appointment' : 'appointments'}';
                        return Semantics(
                          button: true,
                          selected: active,
                          enabled: enabled,
                          label: label,
                          excludeSemantics: true,
                          child: Tooltip(
                            message: label,
                            child: Material(
                              key: ValueKey('month-day-${dayKey(day)}'),
                              color: inMonth ? c.raised : c.surface,
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: enabled ? () => onSelect(day) : null,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: active ? c.accent : null,
                                        border: current
                                            ? Border.all(
                                                color: c.accent,
                                                width: 2,
                                              )
                                            : null,
                                      ),
                                      child: Text(
                                        '${day.day}',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: active
                                              ? c.background
                                              : inMonth
                                              ? c.ink
                                              : c.muted,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      events.isEmpty
                                          ? ''
                                          : '${events.length} ${events.length == 1 ? 'event' : 'events'}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: c.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
