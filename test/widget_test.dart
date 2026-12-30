import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeboard_flutter/domain.dart';
import 'package:homeboard_flutter/main.dart';

class MemoryRepository implements BoardRepository {
  BoardData data = BoardData();
  bool fail = false;
  @override
  Future<BoardData> load() async => data;
  @override
  Future<void> save(BoardData next, int expected) async {
    if (fail) throw StateError('Disk full');
    if (expected != data.revision) throw StateError('Revision conflict');
    data = next;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final fonts = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/inter_regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/inter_medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/inter_semibold.ttf'));
    await fonts.load();
  });
  test(
    'Validated changes survive reload; failed writes do not publish; undo persists',
    () async {
      final repo = MemoryRepository();
      final service = BoardService(repo);
      await service.initialize();
      await service.saveItem('task', 'Buy milk');
      final original = service.data.items.single;
      repo.fail = true;
      await expectLater(service.toggle(original.id), throwsStateError);
      expect(service.data.items.single.done, false);
      repo.fail = false;
      await service.toggle(original.id);
      expect(service.data.items.single.done, true);
      await service.undo();
      expect(service.data.items.single.done, false);
      final again = BoardService(repo);
      await again.initialize();
      expect(again.data.items.single.title, 'Buy milk');
      expect(again.data.items.single.done, false);
    },
  );
  test(
    'Invalid event batches never reach persistence and all-day ordering is correct',
    () async {
      final repo = MemoryRepository();
      final s = BoardService(repo);
      await s.initialize();
      final date = DateTime(2026, 12, 30);
      await expectLater(
        s.saveEvent(title: 'Oops', date: date, start: 600, end: 500),
        throwsArgumentError,
      );
      await expectLater(
        s.saveEvent(title: 'Oops', date: date, start: 600),
        throwsArgumentError,
      );
      expect(repo.data.revision, 0);
      await s.saveEvent(title: 'Timed', date: date, start: 600, end: 660);
      await s.saveEvent(title: 'Holiday', date: date);
      expect(s.data.on(date).map((e) => e.title), ['Holiday', 'Timed']);
      final decoded = BoardData.decode(jsonEncode(s.data.toJson()));
      expect(decoded.events.length, 2);
    },
  );
  test('Preview never persists or edits real records', () async {
    final repo = MemoryRepository();
    final s = BoardService(repo);
    await s.initialize();
    s.setPreview(true);
    await expectLater(s.saveItem('task', 'Fake'), throwsStateError);
    expect(repo.data.items, isEmpty);
  });
  test('Placement planning is atomic and preserves all other dimensions', () {
    for (final portrait in [false, true]) {
      final layout = defaultLayout(portrait);
      expect(layoutValid(layout), true);
      for (final moving in layout) {
        for (int y = 0; y <= 12 - moving.h; y++) {
          for (int x = 0; x <= 12 - moving.w; x++) {
            final planned = planPlacement(
              layout,
              Placement(moving.id, x, y, moving.w, moving.h),
            );
            if (planned != null) {
              expect(layoutValid(planned), true);
              for (final old in layout) {
                final next = planned.firstWhere((p) => p.id == old.id);
                expect(next.w, old.w);
                expect(next.h, old.h);
              }
            }
          }
        }
      }
      expect(planPlacement(layout, Placement('today', 11, 11, 4, 12)), null);
      expect(layout.first.x, 0);
    }
  });
  test('Original timestamped ink survives storage roundtrip', () {
    final ink = InkStroke('stroke', [
      const InkPoint(2.5, 8.2, 123),
      const InkPoint(5.7, 9.1, 145),
    ]);
    final next = BoardData.decode(
      jsonEncode(BoardData(strokes: [ink]).toJson()),
    );
    expect(next.strokes.single.points.last.t, 145);
    expect(next.strokes.single.points.first.x, 2.5);
  });
  testWidgets('Landscape board and tall task editor do not overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.08125;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final s = BoardService(MemoryRepository());
    await s.initialize();
    await tester.pumpWidget(HomeBoardApp(service: s));
    await tester.pumpAndSettle();
    expect(tester.takeException(), null);
    await tester.tap(find.byTooltip('Add To do'));
    await tester.pumpAndSettle();
    expect(find.text('New task'), findsOneWidget);
    expect(tester.takeException(), null);
    final rect = tester.getRect(find.byType(TextField).first);
    expect(rect.width, greaterThan(550));
    await tester.enterText(find.byType(TextField).first, 'A meaningful task');
    await tester.tap(find.text('Save task'));
    await tester.pumpAndSettle();
    expect(s.data.items.single.title, 'A meaningful task');
    expect(tester.takeException(), null);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
  testWidgets(
    'Portrait keeps all destinations and seven day labels without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.08125;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final s = BoardService(MemoryRepository());
      await s.initialize();
      s.setPreview(true);
      await tester.pumpWidget(HomeBoardApp(service: s));
      await tester.pumpAndSettle();
      expect(tester.takeException(), null);
      expect(find.text('Week at a glance'), findsOneWidget);
      expect(find.text('Sample preview · read-only'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Week card includes every event, including the final busy-day record',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final s = BoardService(MemoryRepository());
      await s.initialize();
      final tomorrow = monday(
        DateTime.now(),
      ).add(Duration(days: DateTime.now().weekday == 1 ? 1 : 0));
      for (int i = 0; i < 12; i++) {
        await s.saveEvent(
          title: 'Appointment $i',
          date: tomorrow,
          start: 480 + i * 30,
          end: 500 + i * 30,
        );
      }
      await tester.pumpWidget(HomeBoardApp(service: s));
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              (w.textSpan?.toPlainText() ?? w.data ?? '').contains(
                'Appointment 11',
              ),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), null);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('Photo Wall removes household data from the widget tree', (
    tester,
  ) async {
    final repo = MemoryRepository();
    repo.data = BoardData(
      photoWall: true,
      items: [
        const BoardItem(
          id: 'private',
          title: 'Private household task',
          kind: 'task',
        ),
      ],
    );
    final s = BoardService(repo);
    await s.initialize();
    await tester.pumpWidget(HomeBoardApp(service: s));
    await tester.pumpAndSettle();
    expect(find.text('Private household task'), findsNothing);
    expect(find.text('To do'), findsNothing);
    expect(find.text('Return to board'), findsOneWidget);
    expect(find.text('Your photos belong here'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
  test(
    'Existing five-panel layouts stay valid and new defaults include Notes',
    () {
      const old = [
        Placement('today', 0, 0, 4, 12),
        Placement('week', 4, 0, 4, 6),
        Placement('ink', 4, 6, 4, 6),
        Placement('grocery', 8, 0, 4, 6),
        Placement('task', 8, 6, 4, 6),
      ];
      expect(layoutValid(old), true);
      for (final portrait in [false, true]) {
        final current = defaultLayout(portrait);
        expect(layoutValid(current), true);
        expect(current.any((p) => p.id == 'notes'), true);
      }
      expect(layoutValid([...old, old.first]), false);
    },
  );
  testWidgets(
    'Approved dashboard shows all seven days, Notes below Today and a centered dock',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.08125;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final s = BoardService(MemoryRepository());
      await s.initialize();
      s.setPreview(true);
      await tester.pumpWidget(HomeBoardApp(service: s));
      await tester.pumpAndSettle();
      final mon = monday(DateTime.now());
      for (int i = 0; i < 7; i++) {
        expect(
          find.byKey(ValueKey('week-${dayKey(mon.add(Duration(days: i)))}')),
          findsOneWidget,
        );
      }
      final today = tester.getRect(find.byKey(const ValueKey('today-panel')));
      final notes = tester.getRect(find.byKey(const ValueKey('notes-panel')));
      expect(notes.top, greaterThanOrEqualTo(today.bottom));
      final dock = tester.getRect(
        find.byKey(const ValueKey('navigation-dock')),
      );
      expect(dock.width, lessThan(1500));
      expect(dock.center.dx, closeTo(1920 / 1.08125 / 2, 2));
      final viewport = tester.getRect(
        find.byKey(const ValueKey('week-viewport')),
      );
      final sunday = tester.getRect(
        find.byKey(
          ValueKey('week-${dayKey(mon.add(const Duration(days: 6)))}'),
        ),
      );
      expect(sunday.bottom, lessThanOrEqualTo(viewport.bottom));
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('today-panel')),
          matching: find.text(clockLabel(DateTime.now())),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), null);
      await tester.pumpWidget(const SizedBox());
    },
  );
  test(
    'Photo interval and list spacing migrate, validate and persist without changing records',
    () async {
      final repo = MemoryRepository();
      final service = BoardService(repo);
      await service.initialize();
      await service.saveItem('note', 'Keep this note');
      await service.settings(
        photoIntervalSeconds: 0,
        listDensity: 'comfortable',
      );
      final loaded = BoardData.decode(jsonEncode(repo.data.toJson()));
      expect(loaded.photoIntervalSeconds, 0);
      expect(loaded.listDensity, 'comfortable');
      expect(loaded.items.single.title, 'Keep this note');
      await expectLater(
        service.settings(photoIntervalSeconds: 2),
        throwsArgumentError,
      );
      await expectLater(
        service.settings(listDensity: 'tiny'),
        throwsArgumentError,
      );
      expect(service.data.photoIntervalSeconds, 0);
      final legacy = repo.data.toJson()
        ..remove('photoIntervalSeconds')
        ..remove('listDensity');
      final migrated = BoardData.decode(jsonEncode(legacy));
      expect(migrated.photoIntervalSeconds, 30);
      expect(migrated.listDensity, 'compact');
    },
  );
  testWidgets(
    'Photo controls wake to opaque, fade when idle, and rotation can be disabled',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = MemoryRepository()..data = BoardData(photoWall: true);
      final service = BoardService(repo);
      await service.initialize();
      await tester.pumpWidget(HomeBoardApp(service: service));
      await tester.pumpAndSettle();
      AnimatedOpacity opacity() => tester.widget<AnimatedOpacity>(
        find.byKey(const ValueKey('photo-controls')),
      );
      expect(opacity().opacity, .32);
      await tester.tapAt(const Offset(20, 300));
      await tester.pumpAndSettle();
      expect(opacity().opacity, 1);
      await tester.pump(const Duration(seconds: 9));
      await tester.pumpAndSettle();
      expect(opacity().opacity, .32);
      await tester.tapAt(const Offset(20, 300));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Auto-rotate photos'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is CheckedPopupMenuItem<int> && w.value == 0,
        ),
      );
      await tester.pumpAndSettle();
      expect(service.data.photoIntervalSeconds, 0);
      expect(find.text('Auto-rotate: Off'), findsOneWidget);
      expect(find.text('To do'), findsNothing);
      expect(tester.takeException(), null);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Compact week columns have no pair-height gaps; list density preserves touch targets',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.08125;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = MemoryRepository();
      final service = BoardService(repo);
      await service.initialize();
      service.setPreview(true);
      await tester.pumpWidget(HomeBoardApp(service: service));
      await tester.pumpAndSettle();
      final mon = monday(DateTime.now());
      final tue = tester.getRect(
        find.byKey(
          ValueKey('week-card-${dayKey(mon.add(const Duration(days: 1)))}'),
        ),
      );
      final thu = tester.getRect(
        find.byKey(
          ValueKey('week-card-${dayKey(mon.add(const Duration(days: 3)))}'),
        ),
      );
      expect(thu.top - tue.bottom, closeTo(6, 1));
      final first = tester.getRect(find.byKey(const ValueKey('grocery-row-0')));
      expect(first.height, greaterThanOrEqualTo(48));
      await tester.tap(find.byTooltip('Grocery list spacing'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is CheckedPopupMenuItem<String> && w.value == 'spacious',
        ),
      );
      await tester.pumpAndSettle();
      final roomy = tester.getRect(find.byKey(const ValueKey('grocery-row-0')));
      expect(roomy.height, greaterThan(first.height));
      expect(repo.data.items, isEmpty);
      expect(service.data.listDensity, 'compact');
      expect(tester.takeException(), null);
      await tester.pumpWidget(const SizedBox());
    },
  );
  test(
    'Filled preview has hourly appointments all week and never saves records',
    () async {
      final date = DateTime(2026, 12, 30);
      final fixture = sampleBoard(date, filled: true);
      expect(fixture.events.length, 105);
      expect(
        fixture.events.any(
          (e) => RegExp(r' · (Mon|Tue|Wed|Thu|Fri|Sat|Sun)$').hasMatch(e.title),
        ),
        false,
      );
      for (int day = 0; day < 7; day++) {
        final entries = fixture.on(monday(date).add(Duration(days: day)));
        expect(entries.length, 15);
        expect(entries.where((e) => e.start == null).length, 1);
        expect(
          entries.where((e) => e.start != null).map((e) => e.start),
          List.generate(14, (i) => (7 + i) * 60),
        );
      }
      expect(fixture.items.where((e) => e.kind == 'grocery').length, 24);
      expect(fixture.items.where((e) => e.kind == 'task').length, 24);
      expect(fixture.items.where((e) => e.kind == 'note').length, 10);
      expect(
        jsonEncode(fixture.toJson()),
        jsonEncode(sampleBoard(date, filled: true).toJson()),
      );
      final repo = MemoryRepository();
      final service = BoardService(repo);
      await service.initialize();
      await service.saveItem('note', 'Keep my real note');
      final before = jsonEncode(repo.data.toJson());
      service.setPreview(true, filled: true);
      expect(service.filledPreview, true);
      await expectLater(
        service.saveItem('task', 'Sample mutation'),
        throwsStateError,
      );
      service.setPreview(false);
      expect(service.filledPreview, false);
      expect(jsonEncode(repo.data.toJson()), before);
    },
  );
  for (final portrait in [false, true]) {
    testWidgets(
      'Filled ${portrait ? 'portrait' : 'landscape'} preview scrolls to final events and every list end',
      (tester) async {
        tester.view.physicalSize = portrait
            ? const Size(1080, 1920)
            : const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.08125;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repo = MemoryRepository();
        final service = BoardService(repo);
        await service.initialize();
        service.setPreview(true, filled: true);
        await tester.pumpWidget(HomeBoardApp(service: service));
        await tester.pumpAndSettle();
        expect(find.text('Filled preview · read-only'), findsOneWidget);
        expect(tester.takeException(), null);
        final week = find.byKey(const ValueKey('week-viewport'));
        final weekState = tester.state<ScrollableState>(
          find.descendant(of: week, matching: find.byType(Scrollable)).first,
        );
        expect(weekState.position.maxScrollExtent, greaterThan(0));
        weekState.position.jumpTo(weekState.position.maxScrollExtent);
        await tester.pumpAndSettle();
        final sunday = monday(DateTime.now()).add(const Duration(days: 6));
        final last = sampleBoard(DateTime.now(), filled: true).on(sunday).last;
        final sundayCard = find.byKey(ValueKey('week-card-${dayKey(sunday)}'));
        expect(tester.getRect(sundayCard).overlaps(tester.getRect(week)), true);
        expect(
          find.descendant(
            of: sundayCard,
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Text &&
                  (w.textSpan?.toPlainText() ?? w.data ?? '').contains(
                    last.title,
                  ),
            ),
          ),
          findsOneWidget,
        );
        for (final kind in ['grocery', 'task']) {
          final list = find.byKey(ValueKey('$kind-list'));
          await tester.scrollUntilVisible(
            find.byKey(ValueKey('$kind-row-23')),
            240,
            scrollable: find
                .descendant(of: list, matching: find.byType(Scrollable))
                .first,
          );
          expect(
            tester
                .getRect(find.byKey(ValueKey('$kind-row-23')))
                .overlaps(tester.getRect(list)),
            true,
          );
        }
        await tester.scrollUntilVisible(
          find.text('Sunday reset'),
          240,
          scrollable: find
              .descendant(
                of: find.byKey(const ValueKey('notes-list')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        final todayLast = sampleBoard(
          DateTime.now(),
          filled: true,
        ).on(DateTime.now()).last;
        await tester.scrollUntilVisible(
          find.text(todayLast.title),
          240,
          scrollable: find
              .descendant(
                of: find.byKey(const ValueKey('today-list')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(tester.takeException(), null);
        expect(repo.data.revision, 0);
        expect(repo.data.items, isEmpty);
        expect(repo.data.events, isEmpty);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
