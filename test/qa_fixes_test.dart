import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:homeboard_flutter/ink_editor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeboard_flutter/domain.dart';
import 'package:homeboard_flutter/main.dart';
import 'package:homeboard_flutter/ink_image.dart';

class SerializedRepository implements BoardRepository {
  String json = jsonEncode(BoardData().toJson());
  @override
  Future<BoardData> load() async => BoardData.decode(json);
  @override
  Future<void> save(BoardData next, int expected) async {
    if (BoardData.decode(json).revision != expected) {
      throw StateError('revision');
    }
    json = jsonEncode(next.toJson());
  }
}

void main() {
  test(
    'Nonempty layouts survive save, subsequent writes, reload, restore and undo',
    () async {
      final repo = SerializedRepository();
      final s = BoardService(repo);
      await s.initialize();
      await s.saveItem('task', 'Fictional record');
      await s.saveLayout(false, defaultLayout(false));
      await s.saveLayout(true, compactLayout(true));
      await s.settings(photoFit: 'fill');
      final snapshot = validateBackupData(repo.json);
      final again = BoardService(repo);
      await again.initialize();
      expect(again.data.layouts.keys.toSet(), {'portrait', 'landscape'});
      expect(
        again.data.layouts['landscape']!.map((e) => e.toJson()),
        defaultLayout(false).map((e) => e.toJson()),
      );
      expect(again.data.items.single.title, 'Fictional record');
      expect(again.data.photoFit, 'fill');
      expect(
        () => again.data.layouts['landscape']!.clear(),
        throwsUnsupportedError,
      );
      await again.saveLayout(false, compactLayout(false));
      await again.undo();
      expect(again.data.layouts['landscape']!.first.h, 6);
      await again.restoreBackup(
        snapshot,
        expectedRevision: again.data.revision,
      );
      expect(
        again.data.layouts['portrait']!.map((e) => e.toJson()),
        compactLayout(true).map((e) => e.toJson()),
      );
      final old = jsonDecode(repo.json) as Map<String, dynamic>;
      old.remove('photoFit');
      expect(validateBackupData(jsonEncode(old)).photoFit, 'fit');
      old['photoFit'] = 'invalid';
      expect(() => validateBackupData(jsonEncode(old)), throwsFormatException);
      await expectLater(
        again.settings(photoFit: 'invalid'),
        throwsArgumentError,
      );
    },
  );
  test('Content-focused layouts are valid in both orientations', () {
    for (final portrait in [false, true]) {
      expect(layoutValid(compactLayout(portrait)), true);
    }
  });
  test(
    'Long image preflight preserves ink and requires a readable section',
    () async {
      final long = [
        InkStroke('long', [
          const InkPoint(10, 10, 1),
          const InkPoint(40, 6000, 2),
        ]),
      ];
      final before = jsonEncode(long.map((e) => e.toJson()).toList());
      expect(inkImageNeedsSelection(long), true);
      await expectLater(renderInkImage(long), throwsFormatException);
      expect(jsonEncode(long.map((e) => e.toJson()).toList()), before);
      expect(
        inkImageNeedsSelection([
          InkStroke('short', [
            const InkPoint(10, 10, 1),
            const InkPoint(40, 2000, 2),
          ]),
        ]),
        false,
      );
    },
  );
  for (final portrait in [false, true]) {
    testWidgets(
      'Persistent seven-day navigator and separated editing controls ${portrait ? 'portrait' : 'landscape'}',
      (t) async {
        t.view.physicalSize = portrait
            ? const Size(1080, 1920)
            : const Size(1920, 1080);
        t.view.devicePixelRatio = 1.08125;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final repo = SerializedRepository();
        final s = BoardService(repo);
        await s.initialize();
        s.setPreview(true, filled: true);
        await t.pumpWidget(HomeBoardApp(service: s));
        await t.pumpAndSettle();
        final mon = monday(DateTime.now());
        final keys = [
          for (int i = 0; i < 7; i++)
            ValueKey('week-day-nav-${dayKey(mon.add(Duration(days: i)))}'),
        ];
        final viewport = t.getRect(find.byKey(const ValueKey('week-panel')));
        for (final key in keys) {
          expect(viewport.contains(t.getCenter(find.byKey(key))), true);
        }
        final navTop = t.getTopLeft(find.byKey(keys.last));
        final scroll = t.state<ScrollableState>(
          find
              .descendant(
                of: find.byKey(const ValueKey('week-viewport')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        scroll.position.jumpTo(scroll.position.maxScrollExtent);
        await t.pumpAndSettle();
        expect(t.getTopLeft(find.byKey(keys.last)), navTop);
        await t.tap(find.byKey(keys.last));
        await t.pumpAndSettle();
        expect(
          find.text(
            dayKey(mon.add(const Duration(days: 6))) == dayKey(DateTime.now())
                ? dayLabel(mon.add(const Duration(days: 6)))
                : 'Agenda · ${dayLabel(mon.add(const Duration(days: 6)))}',
          ),
          findsOneWidget,
        ); // Agenda prefix distinguishes browsed date.
        s.setPreview(false);
        await t.pumpAndSettle();
        await t.tap(find.text('Edit'));
        await t.pumpAndSettle();
        final toolbar = t.getRect(
          find.byKey(const ValueKey('edit-toolbar-today')),
        );
        final content = t.getRect(find.byKey(const ValueKey('today-panel')));
        expect(content.top, greaterThanOrEqualTo(toolbar.bottom));
        expect(toolbar.height, greaterThanOrEqualTo(48));
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
      },
    );
  }
  testWidgets(
    'Touch drag persists a collision relocation; other dimensions stay unchanged',
    (t) async {
      t.view.physicalSize = const Size(1920, 1080);
      t.view.devicePixelRatio = 1.08125;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final repo = SerializedRepository();
      final s = BoardService(repo);
      await s.initialize();
      await t.pumpWidget(HomeBoardApp(service: s));
      await t.pumpAndSettle();
      await t.tap(find.text('Edit'));
      await t.pumpAndSettle();
      final today = t.getRect(find.byKey(const ValueKey('dashboard-today')));
      final notes = t.getRect(find.byKey(const ValueKey('dashboard-notes')));
      await t.dragFrom(today.center, Offset(0, notes.top - today.top));
      await t.pumpAndSettle();
      final saved = s.data.layouts['landscape']!;
      expect(saved.firstWhere((e) => e.id == 'today').y, 6);
      for (final old in defaultLayout(false)) {
        final next = saved.firstWhere((e) => e.id == old.id);
        expect(next.w, old.w);
        expect(next.h, old.h);
      }
      final again = BoardService(repo);
      await again.initialize();
      expect(
        again.data.layouts['landscape']!.firstWhere((e) => e.id == 'today').y,
        6,
      );
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Photo fitting is explicit, persisted, and leaves concealment enabled',
    (t) async {
      t.view.physicalSize = const Size(1080, 1920);
      t.view.devicePixelRatio = 1.08125;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final repo = SerializedRepository();
      final s = BoardService(repo);
      await s.initialize();
      await s.settings(
        photos: [
          '/data/user/0/com.homeboard.homeboard_flutter/files/photos/aa.img',
        ],
        photoWall: true,
      );
      await t.pumpWidget(HomeBoardApp(service: s));
      await t.pumpAndSettle();
      expect(t.widget<Image>(find.byType(Image).first).fit, BoxFit.contain);
      await t.tapAt(const Offset(50, 400));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Photo fitting'));
      await t.pumpAndSettle();
      await t.tap(
        find.byWidgetPredicate(
          (w) => w is CheckedPopupMenuItem<String> && w.value == 'fill',
        ),
      );
      await t.pumpAndSettle();
      expect(s.data.photoFit, 'fill');
      expect(s.data.photoWall, true);
      expect(t.widget<Image>(find.byType(Image).first).fit, BoxFit.cover);
      final again = BoardService(repo);
      await again.initialize();
      expect(again.data.photoFit, 'fill');
      expect(again.data.photoWall, true);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Unreadable long pages stop before rendering, upload or draft creation',
    (t) async {
      t.view.physicalSize = const Size(1920, 1080);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final repo = SerializedRepository()
        ..json = jsonEncode(
          BoardData(
            strokes: [
              InkStroke('long', [
                const InkPoint(10, 10, 1),
                const InkPoint(40, 6000, 2),
              ]),
            ],
          ).toJson(),
        );
      final s = BoardService(repo);
      await s.initialize();
      int uploads = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(AndroidBoardRepository.channel, (
            call,
          ) async {
            if (call.method == 'aiStatus') {
              return {'configured': true, 'enabled': true};
            }
            uploads++;
            throw StateError('Unexpected upload');
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(AndroidBoardRepository.channel, null),
      );
      await t.pumpWidget(
        MaterialApp(
          theme: boardTheme('night'),
          home: InkEditor(service: s),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Read handwriting'));
      await t.pumpAndSettle();
      expect(uploads, 0);
      expect(s.data.inkReview, isEmpty);
      expect(s.data.strokes.single.id, 'long');
      expect(
        find.textContaining('too long for one readable image'),
        findsOneWidget,
      );
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Partial batch restriction is disclosed inline before explicit saving',
    (t) async {
      t.view.physicalSize = const Size(1920, 1080);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final repo = SerializedRepository()
        ..json = jsonEncode(
          BoardData(
            strokes: [
              InkStroke('a', [const InkPoint(10, 10, 1)]),
            ],
            inkReview: [
              InkReviewEntry(
                id: 'one',
                kind: 'task',
                rawText: 'Call plumber',
                title: 'Call plumber',
                strokeIds: ['a'],
                checked: true,
              ),
              InkReviewEntry(
                id: 'two',
                kind: 'task',
                rawText: 'Water plants',
                title: 'Water plants',
                strokeIds: ['a'],
                checked: false,
              ),
            ],
          ).toJson(),
        );
      final s = BoardService(repo);
      await s.initialize();
      await t.pumpWidget(
        MaterialApp(
          theme: boardTheme('night'),
          home: InkEditor(service: s),
        ),
      );
      await t.pumpAndSettle();
      expect(
        find.textContaining('Saving part of this handwriting batch'),
        findsOneWidget,
      );
      expect(s.data.items, isEmpty);
      await t.tap(find.text('Select all'));
      await t.pumpAndSettle();
      expect(
        find.textContaining('Saving part of this handwriting batch'),
        findsNothing,
      );
      expect(s.data.items, isEmpty);
      expect(find.text('Save all'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    },
  );
}
