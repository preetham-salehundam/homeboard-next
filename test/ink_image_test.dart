import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:homeboard_flutter/domain.dart';
import 'package:homeboard_flutter/ink_image.dart';

Map<String, dynamic> response() => jsonDecode(
  '''{"passages":[{"source_index":0,"text":"Bike svc tmrw 4:15p-5p"},{"source_index":1,"text":"shop: 2x oat milk, beer + tortilla chips (family size)"}],"items":[{"source_index":0,"kind":"event","title":"Bike service","date":"2026-12-31","start":975,"end":1020,"all_day":false,"groceries":[]},{"source_index":1,"kind":"grocery","title":"Groceries","date":null,"start":null,"end":null,"all_day":false,"groceries":["2x oat milk","beer","tortilla chips (family size)"]}]}''',
);
final ink = [
  InkStroke('original', [InkPoint(10, 20, 1), InkPoint(35, 50, 2)]),
];
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime(2026, 12, 30);
  test(
    'Image envelope preserves model numbers and immutable source identities; proposals preselected',
    () {
      final original = response();
      final result = readKimiImageDrafts(original, ink, now);
      expect(result.length, 2);
      expect(result.first.start, 975);
      expect(result.first.end, 1020);
      expect(result.first.date, '2026-12-31');
      expect(
        result.every(
          (e) => e.checked && !e.added && e.strokeIds.single == 'original',
        ),
        true,
      );
      expect(result[1].groceries, [
        '2x oat milk',
        'beer',
        'tortilla chips (family size)',
      ]);
      expect(original, response());
    },
  );
  test(
    'Image validator rejects known AM shift and a mismatched explicit end without repair',
    () {
      for (final field in ['start', 'end']) {
        final r = response();
        r['items'][0][field] = field == 'start' ? 255 : 1080;
        expect(() => readKimiImageDrafts(r, ink, now), throwsFormatException);
        expect(r['items'][0][field], field == 'start' ? 255 : 1080);
      }
    },
  );
  test(
    'Image validator rejects extra fields, duplicate/noninteger indexes and omitted passage coverage',
    () {
      final extra = response()..['unexpected'] = 'ignored?';
      expect(() => readKimiImageDrafts(extra, ink, now), throwsFormatException);
      for (final index in [0, 1.0, '1', 12]) {
        final r = response();
        r['passages'][1]['source_index'] = index;
        expect(() => readKimiImageDrafts(r, ink, now), throwsFormatException);
      }
      final missing = response();
      missing['items'].removeLast();
      expect(
        () => readKimiImageDrafts(missing, ink, now),
        throwsFormatException,
      );
    },
  );
  test(
    'Image validator rejects date conflict, task time fields and invalid grocery schema',
    () {
      final date = response();
      date['items'][0]['date'] = '2027-01-01';
      expect(() => readKimiImageDrafts(date, ink, now), throwsFormatException);
      final task = response();
      task['items'][0]['kind'] = 'task';
      expect(() => readKimiImageDrafts(task, ink, now), throwsFormatException);
      final grocery = response();
      grocery['items'][1]['groceries'] = [];
      expect(
        () => readKimiImageDrafts(grocery, ink, now),
        throwsFormatException,
      );
    },
  );
  testWidgets(
    'Image render crops to ink with padding, opaque white background and readable dark strokes',
    (tester) async {
      await tester.runAsync(() async {
        final png = await renderInkImage(ink);
        final codec = await ui.instantiateImageCodec(png);
        final frame = await codec.getNextFrame();
        expect(frame.image.width, 130);
        expect(frame.image.height, 140);
        final rgba = await frame.image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        expect(rgba!.getUint8(0), 255);
        expect(rgba.getUint8(3), 255);
        expect(rgba.getUint8((40 * 130 + 40) * 4), lessThan(100));
        frame.image.dispose();
        codec.dispose();
      });
    },
  );
  testWidgets(
    'Image render bounds large canvases to1536 and rejects empty ink',
    (tester) async {
      await tester.runAsync(() async {
        expect(() => renderInkImage([]), throwsFormatException);
        final png = await renderInkImage([
          InkStroke('long', [InkPoint(0, 300, 1), InkPoint(1200, 300, 2)]),
        ]);
        final codec = await ui.instantiateImageCodec(png);
        final frame = await codec.getNextFrame();
        expect(frame.image.width, 1536);
        expect(frame.image.height, lessThan(100));
        frame.image.dispose();
        codec.dispose();
      });
    },
  );
}
