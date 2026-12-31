import 'package:flutter_test/flutter_test.dart';
import 'package:homeboard_flutter/domain.dart';
import 'package:homeboard_flutter/ink_review.dart';

Map<String, dynamic> event({
  String? date,
  int? start = 1200,
  int? end = 1260,
}) => {
  'source_index': 0,
  'kind': 'event',
  'title': 'Painting',
  'date': date,
  'start': start,
  'end': end,
  'all_day': false,
  'groceries': <String>[],
};
List<InkReviewEntry> parse(
  Map<String, dynamic> row,
  DateTime now, {
  String text = 'Painting 8pm',
}) => readCloudDrafts(
  {
    'items': [row],
  },
  [
    InkReviewEntry(id: 'source', rawText: text, strokeIds: ['ink']),
  ],
  schedulingNow: now,
  selectByDefault: true,
);
void main() {
  test(
    'Undated model appointments use today before/equal start, tomorrow only after start',
    () {
      for (final now in [
        DateTime(2026, 12, 31, 2),
        DateTime(2026, 12, 31, 20),
      ]) {
        final row = event(date: '2026-12-31');
        final result = parse(row, now).single;
        expect(result.date, '2026-12-31');
        expect(result.start, 1200);
        expect(result.end, 1260);
        expect(result.checked, true);
        expect(row['date'], '2026-12-31');
      }
      final result = parse(
        event(date: '2027-01-01'),
        DateTime(2026, 12, 31, 20, 1),
      ).single;
      expect(result.date, '2027-01-01');
    },
  );
  test(
    'Invalid staggered day/default duration is rejected without app repair',
    () {
      final wrongDay = event(date: '2027-01-01');
      expect(
        () => parse(wrongDay, DateTime(2026, 12, 31, 2)),
        throwsFormatException,
      );
      expect(wrongDay['date'], '2027-01-01');
      for (final end in [null, 1230, 1320]) {
        final row = event(date: '2026-12-31', end: end);
        expect(
          () => parse(row, DateTime(2026, 12, 31, 2)),
          throwsFormatException,
        );
        expect(row['end'], end);
      }
    },
  );
  test(
    'Explicit written date and end/duration override defaults; uncertain start remains unresolved',
    () {
      final explicit = parse(
        event(date: '2027-01-03', end: 1230),
        DateTime(2026, 12, 31, 22),
        text: 'Painting Sunday 8pm-8:30pm',
      ).single;
      expect(explicit.date, '2027-01-03');
      expect(explicit.end, 1230);
      final writtenDuration = parse(
        event(date: '2027-01-01', end: 1290),
        DateTime(2026, 12, 31, 22),
        text: 'Painting 8pm for 90 minutes',
      ).single;
      expect(writtenDuration.end, 1290);
      final unknown = parse(
        event(date: null, start: null, end: null),
        DateTime(2026, 12, 31, 22),
        text: 'Dinner at 7',
      ).single;
      expect(unknown.date, isNull);
      expect(unknown.start, isNull);
      expect(unknown.end, isNull);
    },
  );
  test(
    'Default crossing midnight stays unresolved, never wrapped or silently shortened',
    () {
      final row = event(date: '2026-12-31', start: 1410, end: null);
      final result = parse(
        row,
        DateTime(2026, 12, 31, 20),
        text: 'Painting 11:30pm',
      ).single;
      expect(result.end, isNull);
      expect(result.problem, 'Choose duration');
      expect(
        () => parse(
          event(date: '2026-12-31', start: 1410, end: 1440),
          DateTime(2026, 12, 31, 20),
          text: 'Painting 11:30pm',
        ),
        throwsFormatException,
      );
    },
  );
  test('Legacy strict callers do not gain implicit scheduling defaults', () {
    expect(
      () => readCloudDrafts(
        {
          'items': [event(date: '2026-12-31')],
        },
        [
          InkReviewEntry(id: 'a', rawText: 'Painting 8pm', strokeIds: ['ink']),
        ],
      ),
      throwsFormatException,
    );
  });
}
