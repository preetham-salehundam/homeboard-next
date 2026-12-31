import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeboard_flutter/domain.dart';
import 'package:homeboard_flutter/ink_editor.dart';
import 'package:homeboard_flutter/main.dart';
import 'ink_review_test.dart' show ReviewRepository, line;

void main() {
  testWidgets(
    'Valid groceries enable Save all without a review step and save only on tap',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = ReviewRepository()
        ..data = BoardData(
          strokes: [line('a', 10, 20)],
          inkReview: [
            InkReviewEntry(
              id: 'p',
              rawText: 'milk, beer',
              kind: 'grocery',
              title: 'Groceries',
              groceries: ['milk', 'beer'],
              strokeIds: ['a'],
              checked: true,
            ),
          ],
        );
      final s = BoardService(repo);
      await s.initialize();
      await tester.pumpWidget(
        MaterialApp(
          theme: boardTheme('night'),
          home: InkEditor(service: s),
        ),
      );
      await tester.pumpAndSettle();
      expect(s.data.items, isEmpty);
      expect(find.text('Review items'), findsNothing);
      final button = find.widgetWithText(FilledButton, 'Save all');
      expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(s.data.items.map((e) => e.title), ['milk', 'beer']);
      expect(s.data.inkReview.single.added, true);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
