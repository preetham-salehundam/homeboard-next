import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeboard_flutter/domain.dart';
import 'package:homeboard_flutter/ink_editor.dart';
import 'package:homeboard_flutter/main.dart';
import 'ink_review_test.dart' show ReviewRepository;

void main() {
  testWidgets(
    'Move scrolls without drawing; pen writes below the original page; scrollbar stays interactive',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = ReviewRepository();
      final service = BoardService(repo);
      await service.initialize();
      await tester.pumpWidget(
        MaterialApp(
          theme: boardTheme('night'),
          home: InkEditor(service: service),
        ),
      );
      await tester.pumpAndSettle();
      final scroll = tester.widget<SingleChildScrollView>(
        find.byKey(const ValueKey('ink-scroll')),
      );
      final controller = scroll.controller!;
      final top = tester.getTopLeft(find.byKey(const ValueKey('ink-scroll')));
      final pen = await tester.startGesture(top + const Offset(200, 100));
      await pen.moveBy(const Offset(50, 60));
      await pen.up();
      await tester.pumpAndSettle();
      expect(controller.offset, 0);
      expect(service.data.strokes.length, 1);
      final original = service.data.strokes.first;
      final bar = tester.getRect(find.byType(Scrollbar).first);
      final thumb = await tester.startGesture(
        Offset(bar.right - 7, bar.top + 40),
      );
      await thumb.moveBy(const Offset(0, 300));
      await thumb.up();
      await tester.pumpAndSettle();
      expect(controller.offset, greaterThan(0));
      expect(service.data.strokes.length, 1);
      controller.jumpTo(0);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Move'));
      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(const ValueKey('ink-scroll')),
        const Offset(0, -1300),
      );
      await tester.pumpAndSettle();
      expect(controller.offset, greaterThan(900));
      expect(service.data.strokes.length, 1);
      await tester.tap(find.text('Write'));
      await tester.pumpAndSettle();
      final next = await tester.startGesture(top + const Offset(220, 120));
      await next.moveBy(const Offset(60, 50));
      await next.up();
      await tester.pumpAndSettle();
      expect(service.data.strokes.length, 2);
      expect(service.data.strokes.last.points.first.y, greaterThan(700));
      expect(service.data.strokes.first.toJson(), original.toJson());
      expect(
        tester.widget<Scrollbar>(find.byType(Scrollbar).first).interactive,
        true,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
