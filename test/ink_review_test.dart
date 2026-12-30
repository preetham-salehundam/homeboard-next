import 'dart:convert';
import 'dart:async';
import 'package:homeboard_flutter/ink_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeboard_flutter/domain.dart';
import 'package:homeboard_flutter/ink_review.dart';
import 'package:homeboard_flutter/ink_editor.dart';
import 'package:homeboard_flutter/main.dart';

class ReviewRepository implements BoardRepository {
  BoardData data = BoardData();
  bool fail = false;
  Completer<void>? gate;
  @override
  Future<BoardData> load() async => data;
  @override
  Future<void> save(BoardData next, int expected) async {
    if (fail) throw StateError('Disk failure');
    if (gate != null) await gate!.future;
    if (expected != data.revision) throw StateError('Revision conflict');
    data = next;
  }
}

InkStroke line(String id, double x, double y) =>
    InkStroke(id, [InkPoint(x, y, 1), InkPoint(x + 25, y + 30, 30)]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final fonts = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/inter_regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/inter_medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/inter_semibold.ttf'));
    await fonts.load();
  });
  final now = DateTime(2026, 12, 30, 10);
  test(
    'Clear review removes pending rows and archives receipts without deleting ink or records',
    () async {
      final repo = ReviewRepository();
      repo.data = BoardData(strokes: [line('a', 10, 20), line('b', 10, 160)]);
      final service = BoardService(repo);
      await service.initialize();
      final saved = localInkDraft('Call the plumber', [
        'a',
      ], now).copy(checked: true);
      final pending = localInkDraft('Bring a blanket', ['b'], now);
      await service.saveInkReview([saved, pending]);
      await service.commitInkReview([saved.id]);
      final count = service.data.items.length;
      await service.clearInkReview();
      expect(service.data.items.length, count);
      expect(service.data.strokes.length, 2);
      expect(service.data.inkReview.length, 1);
      expect(service.data.inkReview.single.archived, true);
      expect(service.data.inkReview.single.added, true);
      final roundtrip = BoardData.decode(jsonEncode(service.data.toJson()));
      expect(roundtrip.inkReview.single.archived, true);
      await service.undo();
      expect(service.data.inkReview.length, 2);
      expect(service.data.inkReview.first.archived, false);
    },
  );
  testWidgets(
    'Canvas border matches the writable hit area and review clearing requires confirmation',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = ReviewRepository();
      repo.data = BoardData(
        strokes: [line('a', 10, 20)],
        inkReview: [
          localInkDraft('Bring a blanket', ['a'], now),
        ],
      );
      final service = BoardService(repo);
      await service.initialize();
      await tester.pumpWidget(
        MaterialApp(
          theme: boardTheme('night'),
          home: InkEditor(service: service),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(const ValueKey('ink-writing-surface'))),
        tester.getSize(find.byKey(const ValueKey('ink-canvas'))),
      );
      await tester.tap(find.text('Clear review'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(service.data.inkReview.length, 1);
      await tester.tap(find.text('Clear review'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear review list'));
      await tester.pumpAndSettle();
      expect(service.data.inkReview, isEmpty);
      expect(service.data.strokes.length, 1);
      expect(service.data.items, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );
  test(
    'Explicit local times and durations cannot be shifted by model timezone arithmetic',
    () {
      final source = localInkDraft('Soccer 8pm tomo', ['a'], now);
      final row = <String, dynamic>{
        'source_index': 0,
        'kind': 'event',
        'title': 'Soccer',
        'date': '2026-12-31',
        'start': 900,
        'end': null,
        'all_day': false,
        'groceries': <String>[],
      };
      expect(
        () => readCloudDrafts(
          {
            'items': [row],
          },
          [source],
        ),
        throwsFormatException,
      );
      expect(
        readCloudDrafts(
          {
            'items': [
              {...row, 'start': 1200},
            ],
          },
          [source],
        ).single.start,
        1200,
      );
      final dinner = localInkDraft('Dinner Friday 6pm for 90 minutes', [
        'b',
      ], now);
      expect(
        () => readCloudDrafts(
          {
            'items': [
              {
                ...row,
                'title': 'Dinner',
                'date': '2027-01-01',
                'start': 1080,
                'end': 1230,
              },
            ],
          },
          [dinner],
        ),
        throwsFormatException,
      );
      expect(
        readCloudDrafts(
          {
            'items': [
              {
                ...row,
                'title': 'Dinner',
                'date': '2027-01-01',
                'start': 1080,
                'end': 1170,
              },
            ],
          },
          [dinner],
        ).single.end,
        1170,
      );
    },
  );
  test(
    'Cloud field guards accept clear temporal shorthand without guessing',
    () {
      final source = localInkDraft('Bike svc tmrw 4:15p–5p', ['a'], now);
      final row = <String, dynamic>{
        'source_index': 0,
        'kind': 'event',
        'title': 'Bike service',
        'date': '2026-12-31',
        'start': 975,
        'end': 1020,
        'all_day': false,
        'groceries': <String>[],
      };
      final result = readCloudDrafts(
        {
          'items': [row],
        },
        [source],
      );
      expect(result.single.problem, null);
      expect(result.single.rawText, 'Bike svc tmrw 4:15p–5p');
      expect(result.single.checked, false);
      final shortTomorrow = localInkDraft('Soccer 8pm tomo', ['b'], now);
      final soccer = {...row, 'title': 'Soccer', 'start': 1200, 'end': null};
      expect(
        readCloudDrafts(
          {
            'items': [soccer],
          },
          [shortTomorrow],
        ).single.date,
        '2026-12-31',
      );
      expect(
        () => readCloudDrafts(
          {
            'items': [row],
          },
          [
            localInkDraft('Lunch at 7', ['a'], now),
          ],
        ),
        throwsFormatException,
      );
      expect(
        () => readCloudDrafts(
          {
            'items': [
              {...row, 'date': null, 'end': null},
            ],
          },
          [
            localInkDraft('Buy a 6pack', ['a'], now),
          ],
        ),
        throwsFormatException,
      );
    },
  );
  test(
    'Geometry separates lines and distant columns while joining word strokes',
    () {
      final source = [
        line('a', 10, 20),
        line('b', 45, 20),
        line('c', 10, 160),
        line('d', 700, 20),
      ];
      final groups = groupInk(source);
      expect(groups.length, 3);
      expect(groups.first.map((s) => s.id), ['a', 'b']);
      expect(
        groups.expand((g) => g).map((s) => s.id).toSet(),
        source.map((s) => s.id).toSet(),
      );
    },
  );
  test(
    'Local draft extracts explicit time and date; never invents duration/date',
    () {
      final draft = localInkDraft('Tennis at 6pm', ['a'], now);
      expect(draft.kind, 'event');
      expect(draft.title, 'Tennis');
      expect(draft.start, 1080);
      expect(draft.date, null);
      expect(draft.end, null);
      expect(draft.problem, 'Choose day');
      final tomorrow = localInkDraft('Tennis tomorrow 6pm', ['a'], now);
      expect(tomorrow.date, '2026-12-31');
      expect(tomorrow.title, 'Tennis');
      expect(tomorrow.problem, 'Choose duration');
      final range = localInkDraft('Tennis tomorrow from 6pm to 7pm', [
        'a',
      ], now);
      expect(range.start, 1080);
      expect(range.end, 1140);
      expect(range.problem, null);
      expect(localInkDraft('Milk 6 pack', ['a'], now).start, null);
      expect(
        localInkDraft('Tennis every Friday 6pm', ['a'], now).kind,
        'unknown',
      );
      expect(localInkDraft('Meeting next Friday 6pm', ['a'], now).date, null);
    },
  );
  test(
    'Drinks beer and snack groceries remain separate unreviewed candidates',
    () {
      final e = localInkDraft('beer, drinks, chips', ['a'], now);
      expect(e.kind, 'grocery');
      expect(e.groceries, ['beer', 'drinks', 'chips']);
      expect(e.problem, 'Review items');
      for (final word in [
        'beer',
        'drinks',
        'chips',
        'snacks',
        'soda',
        'juice',
      ]) {
        expect(localInkDraft(word, ['a'], now).kind, 'grocery');
      }
      expect(localInkDraft('Drinks Friday at 6pm', ['a'], now).kind, 'event');
      expect(localInkDraft('Water plants', ['a'], now).kind, 'task');
      final uncertain = localInkDraft('beer, drinks, c chips', ['a'], now);
      expect(uncertain.rawText, 'beer, drinks, c chips');
      expect(uncertain.groceries, ['beer', 'drinks', 'c chips']);
      expect(uncertain.checked, false);
    },
  );
  test(
    'Grocery suggestions need explicit per-item review; type stays editable',
    () {
      final e = localInkDraft('milk, eggs, bread', ['a'], now);
      expect(e.kind, 'grocery');
      expect(e.groceries, ['milk', 'eggs', 'bread']);
      expect(e.problem, 'Review items');
      expect(e.copy(itemsReviewed: true).problem, null);
      expect(e.copy(kind: 'note').problem, null);
      expect(localInkDraft('oat milk', ['a'], now).groceries, ['oat milk']);
      expect(localInkDraft('Call the plumber', ['a'], now).kind, 'task');
    },
  );
  test(
    'Strict AI validation rejects omitted, invented-source and malformed fields',
    () {
      final source = [
        localInkDraft('Tennis 6pm', ['a'], now),
        localInkDraft('Milk', ['b'], now),
      ];
      Map<String, dynamic> item(int index) => {
        'source_index': index,
        'kind': 'event',
        'title': 'Tennis',
        'date': null,
        'start': 1080,
        'end': null,
        'all_day': false,
        'groceries': <String>[],
      };
      expect(
        () => readCloudDrafts({
          'items': [item(0)],
        }, source),
        throwsFormatException,
      );
      expect(
        () => readCloudDrafts({
          'items': [item(0), item(9)],
        }, source),
        throwsFormatException,
      );
      expect(
        () => readCloudDrafts({
          'items': [
            item(0),
            {...item(1), 'date': '2026-02-31'},
          ],
        }, source),
        throwsFormatException,
      );
      expect(
        () => readCloudDrafts({
          'items': [
            item(0),
            {...item(1), 'sql': 'DELETE'},
          ],
        }, source),
        throwsFormatException,
      );
      final parsed = readCloudDrafts({
        'items': [
          item(0),
          {
            ...item(1),
            'kind': 'grocery',
            'title': 'Milk',
            'start': null,
            'groceries': ['Milk'],
          },
        ],
      }, source);
      expect(parsed.first.strokeIds, ['a']);
      expect(parsed.first.date, null);
      expect(parsed.first.end, null);
      expect(parsed.first.checked, false);
    },
  );
  test(
    'Mixed save is atomic, durable, idempotent and leaves ink/preferences unchanged',
    () async {
      final repo = ReviewRepository();
      final s = BoardService(repo);
      await s.initialize();
      final original = [
        line('a', 10, 20),
        line('b', 10, 160),
        line('c', 10, 300),
      ];
      await s.saveInk(original);
      final event = localInkDraft('Tennis tomorrow 6pm', [
        'a',
      ], now).copy(end: 1140, checked: true);
      final grocery = localInkDraft('milk, eggs, bread', [
        'b',
      ], now).copy(itemsReviewed: true, checked: true);
      final note = localInkDraft('Bring picnic blanket', ['c'], now);
      await s.saveInkReview([event, grocery, note]);
      repo.fail = true;
      await expectLater(
        s.commitInkReview([event.id, grocery.id]),
        throwsStateError,
      );
      expect(s.data.events, isEmpty);
      expect(s.data.items, isEmpty);
      expect(s.data.inkReview.any((e) => e.added), false);
      repo.fail = false;
      expect(await s.commitInkReview([event.id, grocery.id]), 4);
      expect(s.data.events.single.title, 'Tennis');
      expect(s.data.items.length, 3);
      expect(s.data.inkReview.last.added, false);
      expect(
        jsonEncode(s.data.strokes.map((e) => e.toJson()).toList()),
        jsonEncode(original.map((e) => e.toJson()).toList()),
      );
      final reload = BoardService(repo);
      await reload.initialize();
      await expectLater(reload.commitInkReview([event.id]), throwsStateError);
      final restored = BoardData.decode(jsonEncode(repo.data.toJson()));
      expect(restored.inkReview.first.added, true);
      expect(restored.palette, 'night');
      expect(restored.photoIntervalSeconds, 30);
      await s.undo();
      expect(s.data.events, isEmpty);
      expect(s.data.items, isEmpty);
      expect(s.data.inkReview.first.added, false);
    },
  );
  test(
    'Missing fields and erased source reject the entire selected batch',
    () async {
      final repo = ReviewRepository();
      final s = BoardService(repo);
      await s.initialize();
      await s.saveInk([line('a', 10, 20), line('b', 10, 160)]);
      final a = localInkDraft('Call plumber', ['a'], now),
          b = localInkDraft('Tennis 6pm', ['b'], now);
      await s.saveInkReview([a, b]);
      await expectLater(s.commitInkReview([a.id, b.id]), throwsArgumentError);
      expect(s.data.items, isEmpty);
      await s.saveInk([]);
      await expectLater(s.commitInkReview([a.id]), throwsStateError);
      expect(s.data.items, isEmpty);
      final old = s.data.toJson()..remove('inkReview');
      expect(BoardData.decode(jsonEncode(old)).inkReview, isEmpty);
    },
  );
  testWidgets(
    'Split and combine preserve source ink and durable unsaved drafts',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.08125;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = ReviewRepository();
      repo.data = BoardData(strokes: [line('a', 10, 20)]);
      final s = BoardService(repo);
      await s.initialize();
      await s.saveInkReview([
        localInkDraft('Call plumber\nBring picnic blanket', ['a'], now),
      ]);
      Widget screen() => MaterialApp(
        theme: boardTheme('night'),
        home: InkEditor(service: s),
      );
      await tester.pumpWidget(screen());
      await tester.pumpAndSettle();
      final compactHeight = tester
          .getSize(find.byKey(const ValueKey('ink-review-drawer')))
          .height;
      expect(compactHeight, lessThan(340));
      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Split'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        'Call plumber\nBring picnic blanket',
      );
      await tester.tap(find.text('Split into items'));
      await tester.pumpAndSettle();
      expect(s.data.inkReview.length, 2);
      expect(
        tester.getSize(find.byKey(const ValueKey('ink-review-drawer'))).height,
        greaterThan(compactHeight),
      );
      expect(s.data.strokes.length, 1);
      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Checkbox).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Combine'));
      await tester.pumpAndSettle();
      expect(s.data.inkReview.length, 1);
      expect(s.data.inkReview.single.strokeIds, ['a']);
      expect(s.data.items, isEmpty);
      expect(s.data.events, isEmpty);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(screen());
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ink-review-drawer')), findsOneWidget);
      expect(
        s.data.inkReview.single.rawText,
        'Call plumber\nBring picnic blanket',
      );
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Cancel ignores late recognition without losing original strokes',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.08125;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = ReviewRepository();
      repo.data = BoardData(strokes: [line('a', 10, 20)]);
      final s = BoardService(repo);
      await s.initialize();
      final reply = Completer<List<String>>();
      await tester.pumpWidget(
        MaterialApp(
          theme: boardTheme('night'),
          home: InkEditor(service: s, reader: (_) => reply.future),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review handwriting'));
      await tester.pump();
      await tester.tap(find.text('Stop review'));
      await tester.pump();
      reply.complete(['Call plumber']);
      await tester.pumpAndSettle();
      expect(s.data.inkReview, isEmpty);
      expect(s.data.strokes.single.id, 'a');
      expect(s.data.items, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('Writing continues while a previous stroke is still saving', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.08125;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = ReviewRepository();
    final s = BoardService(repo);
    await s.initialize();
    repo.gate = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        theme: boardTheme('night'),
        home: InkEditor(service: s),
      ),
    );
    await tester.pumpAndSettle();
    final center = tester.getCenter(find.byKey(const ValueKey('ink-canvas')));
    for (int i = 0; i < 2; i++) {
      final gesture = await tester.startGesture(
        center + Offset(i * 60, 0),
        pointer: i + 1,
      );
      await gesture.moveBy(const Offset(20, 20));
      await gesture.up();
      await tester.pump();
    }
    final painter =
        tester
                .widget<CustomPaint>(find.byKey(const ValueKey('ink-canvas')))
                .painter
            as InkPainter;
    expect(painter.strokes.length, 2);
    repo.gate!.complete();
    await tester.pumpAndSettle();
    expect(s.data.strokes.length, 2);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'Super VL receives reviewed ML text; invalid refresh preserves drafts; selected save uses domain action',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.08125;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      int requests = 0;
      bool malformed = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(AndroidBoardRepository.channel, (
            call,
          ) async {
            if (call.method == 'aiStatus') {
              return {'configured': true, 'enabled': true};
            }
            if (call.method == 'aiExtract') {
              requests++;
              final args = Map<String, dynamic>.from(call.arguments);
              expect(args.keys.toSet(), {
                'texts',
                'localDate',
                'offsetMinutes',
              });
              expect(args['texts'], ['Tennis tomorrow 6pm for 1 hour']);
              final base = DateTime.parse(args['localDate']);
              return jsonEncode({
                'items': [
                  {
                    'source_index': 0,
                    'kind': 'event',
                    'title': 'Tennis',
                    'date': dayKey(
                      DateTime(base.year, base.month, base.day + 1),
                    ),
                    'start': 1080,
                    'end': 1140,
                    'all_day': false,
                    'groceries': <String>[],
                    if (malformed) 'unexpected': 'rejected',
                  },
                ],
              });
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(AndroidBoardRepository.channel, null),
      );
      final repo = ReviewRepository();
      repo.data = BoardData(strokes: [line('a', 10, 20)]);
      final s = BoardService(repo);
      await s.initialize();
      await tester.pumpWidget(
        MaterialApp(
          theme: boardTheme('night'),
          home: InkEditor(
            service: s,
            reader: (_) async => ['Tennis tomorrow 6pm for 1 hour'],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review handwriting'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        requests,
        0,
      ); // Local recognition never uploads without preview approval.
      expect(
        find.textContaining('Tennis tomorrow 6pm for 1 hour'),
        findsWidgets,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(requests, 0);
      await tester.tap(find.text('Organize with Super VL'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(requests, 0);
      await tester.tap(find.text('Send text to Super VL'));
      await tester.pumpAndSettle();
      expect(requests, 1);
      expect(s.data.inkReview.single.start, 1080);
      expect(s.data.inkReview.single.end, 1140);
      expect(s.data.inkReview.single.checked, false);
      final previous = jsonEncode(
        s.data.inkReview.map((e) => e.toJson()).toList(),
      );
      malformed = true;
      await tester.tap(find.text('Organize with Super VL'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Send text to Super VL'),
        ),
      );
      await tester.pumpAndSettle();
      expect(requests, 2);
      expect(
        jsonEncode(s.data.inkReview.map((e) => e.toJson()).toList()),
        previous,
      );
      expect(s.data.events, isEmpty);
      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save selected'));
      await tester.pumpAndSettle();
      expect(s.data.events.single.title, 'Tennis');
      expect(s.data.events.single.start, 1080);
      expect(s.data.events.single.end, 1140);
      expect(s.data.inkReview.single.added, true);
      expect(s.data.strokes.single.id, 'a');
      expect(requests, 2); // Saving never makes another model request.
      expect(tester.takeException(), null);
      await tester.pumpWidget(const SizedBox());
    },
  );
  for (final portrait in [false, true]) {
    testWidgets(
      'Batch review ${portrait ? 'portrait' : 'landscape'} fits, preserves edits and never re-reads handled ink',
      (tester) async {
        tester.view.physicalSize = portrait
            ? const Size(1080, 1920)
            : const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.08125;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              AndroidBoardRepository.channel,
              (call) async => call.method == 'aiStatus'
                  ? {'configured': false, 'enabled': false}
                  : null,
            );
        addTearDown(
          () => TestDefaultBinaryMessengerBinding
              .instance
              .defaultBinaryMessenger
              .setMockMethodCallHandler(AndroidBoardRepository.channel, null),
        );
        final repo = ReviewRepository();
        repo.data = BoardData(
          strokes: [
            line('a', 10, 20),
            line('b', 10, 160),
            line('c', 10, 300),
            line('d', 10, 440),
          ],
        );
        final s = BoardService(repo);
        await s.initialize();
        int calls = 0;
        final texts = [
          'Tennis tomorrow 6pm',
          'milk, eggs, bread',
          'Call the plumber',
          'Bring picnic blanket',
        ];
        await tester.pumpWidget(
          MaterialApp(
            theme: boardTheme('night'),
            home: InkEditor(service: s, reader: (_) async => [texts[calls++]]),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('ink-review-drawer')), findsNothing);
        await tester.tap(find.text('Review handwriting'));
        await tester.pumpAndSettle();
        expect(calls, 4);
        expect(s.data.inkReview.length, 4);
        expect(s.data.events, isEmpty);
        expect(s.data.items, isEmpty);
        expect(tester.takeException(), null);
        expect(find.text('Choose duration'), findsOneWidget);
        expect(find.text('Review items'), findsOneWidget);
        await tester.tap(find.text('Back to writing'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Review handwriting'));
        await tester.pumpAndSettle();
        expect(calls, 4);
        expect(s.data.inkReview.length, 4);
        final boxes = find.byType(Checkbox);
        await tester.tap(boxes.at(2));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save selected'));
        await tester.pumpAndSettle();
        expect(s.data.items.single.title, 'Call the plumber');
        expect(s.data.inkReview[2].added, true);
        expect(s.data.strokes.length, 4);
        expect(tester.takeException(), null);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
