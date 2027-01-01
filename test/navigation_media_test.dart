import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeboard_flutter/domain.dart';
import 'package:homeboard_flutter/main.dart';
import 'package:homeboard_flutter/media_shortcuts.dart';
import 'package:homeboard_flutter/month_calendar.dart';
import 'widget_test.dart' show MemoryRepository;

void main() {
  for (final portrait in [false, true]) {
    testWidgets(
      'Dock omits AI and Weather, settings retains secure AI access ${portrait ? 'portrait' : 'landscape'}',
      (t) async {
        t.view.physicalSize = portrait
            ? const Size(1080, 1920)
            : const Size(1920, 1080);
        t.view.devicePixelRatio = 1.08125;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final calls = <String>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(AndroidBoardRepository.channel, (
              call,
            ) async {
              calls.add(call.method);
              if (call.method == 'aiStatus') {
                return {'configured': false, 'enabled': false};
              }
              return null;
            });
        addTearDown(
          () => TestDefaultBinaryMessengerBinding
              .instance
              .defaultBinaryMessenger
              .setMockMethodCallHandler(AndroidBoardRepository.channel, null),
        );
        final s = BoardService(MemoryRepository());
        await s.initialize();
        await t.pumpWidget(HomeBoardApp(service: s));
        await t.pumpAndSettle();
        final dock = find.byKey(const ValueKey('navigation-dock'));
        expect(
          find.descendant(of: dock, matching: find.text('AI')),
          findsNothing,
        );
        expect(
          find.descendant(of: dock, matching: find.text('Weather')),
          findsNothing,
        );
        expect(
          find.descendant(of: dock, matching: find.text('Media')),
          findsOneWidget,
        );
        await t.tap(find.text('Settings'));
        await t.pumpAndSettle();
        await t.ensureVisible(find.text('Handwriting AI'));
        await t.tap(find.text('Handwriting AI'));
        await t.pumpAndSettle();
        expect(calls.contains('aiStatus'), true);
        expect(calls.contains('aiSecureInput'), true);
        expect(find.text('Save AI settings'), findsOneWidget);
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
      },
    );
  }
  testWidgets(
    'Media requires a choice; each shortcut invokes its fixed service ID and never writes the board',
    (t) async {
      t.view.physicalSize = const Size(1920, 1080);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final destinations = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(AndroidBoardRepository.channel, (
            call,
          ) async {
            if (call.method == 'openMedia') {
              expect((call.arguments as Map).keys, ['service']);
              destinations.add(call.arguments['service'] as String);
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(AndroidBoardRepository.channel, null),
      );
      final s = BoardService(MemoryRepository());
      await s.initialize();
      await t.pumpWidget(HomeBoardApp(service: s));
      await t.pumpAndSettle();
      await t.tap(find.text('Media'));
      await t.pumpAndSettle();
      expect(destinations, isEmpty);
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(destinations, isEmpty);
      for (final shortcut in videoShortcuts) {
        await t.tap(find.text('Media'));
        await t.pumpAndSettle();
        await t.tap(find.text(shortcut.$2));
        await t.pumpAndSettle();
      }
      expect(destinations, ['youtube', 'youtube_tv']);
      expect(s.data.revision, 0);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Unavailable Firefox produces an actionable error instead of a success message',
    (t) async {
      t.view.physicalSize = const Size(1080, 1920);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(AndroidBoardRepository.channel, (
            call,
          ) async {
            if (call.method == 'openMedia') {
              throw PlatformException(
                code: 'media_unavailable',
                message: 'Firefox is not installed or enabled.',
              );
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(AndroidBoardRepository.channel, null),
      );
      final s = BoardService(MemoryRepository());
      await s.initialize();
      await t.pumpWidget(HomeBoardApp(service: s));
      await t.pumpAndSettle();
      await t.tap(find.text('Media'));
      await t.pumpAndSettle();
      await t.tap(find.text('YouTube TV'));
      await t.pumpAndSettle();
      expect(find.text('Could not open YouTube TV'), findsOneWidget);
      expect(find.text('Firefox is not installed or enabled.'), findsOneWidget);
      expect(s.data.revision, 0);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    },
  );
  for (final portrait in [false, true]) {
    testWidgets(
      'Calendar month and Planner week are distinct without record writes ${portrait ? 'portrait' : 'landscape'}',
      (t) async {
        t.view.physicalSize = portrait
            ? const Size(1080, 1920)
            : const Size(1920, 1080);
        t.view.devicePixelRatio = 1.08125;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final s = BoardService(MemoryRepository());
        await s.initialize();
        s.setPreview(true, filled: true);
        await t.pumpWidget(HomeBoardApp(service: s));
        await t.pumpAndSettle();
        await t.tap(find.text('Calendar'));
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('month-calendar')), findsOneWidget);
        expect(find.text('Week at a glance'), findsNothing);
        final now = DateTime.now(),
            first = DateTime(DateTime.now().year, DateTime.now().month, 1);
        final cell = find.byKey(ValueKey('month-day-${dayKey(first)}'));
        expect(
          t
              .getRect(find.byKey(const ValueKey('month-calendar')))
              .contains(t.getCenter(cell)),
          true,
        );
        await t.tap(cell);
        await t.pumpAndSettle();
        final title = dayKey(first) == dayKey(now)
            ? dayLabel(first)
            : 'Agenda · ${dayLabel(first)}';
        expect(find.text(title), findsOneWidget);
        await t.tap(find.text('Planner'));
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('month-calendar')), findsNothing);
        expect(find.text('Week at a glance'), findsOneWidget);
        expect(s.data.revision, 0);
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
      },
    );
  }
  testWidgets(
    'Month navigation clamps leap dates and protects appointment date boundaries',
    (t) async {
      t.view.physicalSize = const Size(1200, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      DateTime selected = DateTime(2028, 1, 31);
      late StateSetter update;
      await t.pumpWidget(
        MaterialApp(
          theme: boardTheme('night'),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                update = setState;
                return MonthCalendar(
                  board: BoardData(),
                  selected: selected,
                  today: DateTime(2028, 1, 31),
                  onSelect: (v) => setState(() => selected = v),
                );
              },
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Next month'));
      await t.pumpAndSettle();
      expect(dayKey(selected), '2028-02-29');
      expect(find.text('February 2028'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('month-day-2028-02-29')),
        findsOneWidget,
      );
      update(() => selected = DateTime(2000, 1, 1));
      await t.pumpAndSettle();
      expect(
        t
            .widget<IconButton>(
              find.byWidgetPredicate(
                (w) => w is IconButton && w.tooltip == 'Previous month',
              ),
            )
            .onPressed,
        isNull,
      );
      update(() => selected = DateTime(2100, 12, 31));
      await t.pumpAndSettle();
      expect(
        t
            .widget<IconButton>(
              find.byWidgetPredicate(
                (w) => w is IconButton && w.tooltip == 'Next month',
              ),
            )
            .onPressed,
        isNull,
      );
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    },
  );
}
