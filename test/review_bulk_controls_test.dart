import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeboard_flutter/domain.dart';
import 'package:homeboard_flutter/ink_editor.dart';
import 'package:homeboard_flutter/main.dart';

class Repo implements BoardRepository {
  BoardData data = BoardData();
  @override
  Future<BoardData> load() async => data;
  @override
  Future<void> save(BoardData next, int expected) async {
    if (data.revision != expected) throw StateError('revision');
    data = next;
  }
}

void main() {
  for (final portrait in [false, true]) {
    testWidgets(
      'Bulk selection and direct delete work in ${portrait ? 'portrait' : 'landscape'} without deleting original ink',
      (tester) async {
        tester.view.physicalSize = portrait
            ? const Size(1080, 1920)
            : const Size(1920, 1080);
        tester.view.devicePixelRatio = 1.08125;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final strokes = [
          InkStroke('a', [InkPoint(10, 10, 1)]),
          InkStroke('b', [InkPoint(10, 50, 2)]),
        ];
        final repo = Repo()
          ..data = BoardData(
            strokes: strokes,
            inkReview: [
              InkReviewEntry(
                id: 'one',
                rawText: 'Call plumber',
                title: 'Call plumber',
                kind: 'task',
                strokeIds: ['a'],
                checked: true,
              ),
              InkReviewEntry(
                id: 'two',
                rawText: 'Water plants',
                title: 'Water plants',
                kind: 'task',
                strokeIds: ['b'],
                checked: true,
              ),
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
        expect(find.text('Save all'), findsOneWidget);
        expect(find.text('Clear review'), findsNothing);
        expect(find.byKey(const ValueKey('clear-review')), findsOneWidget);
        await tester.tap(find.text('Deselect all'));
        await tester.pumpAndSettle();
        expect(service.data.inkReview.every((e) => !e.checked), true);
        expect(
          tester
              .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Save selected'),
              )
              .onPressed,
          isNull,
        );
        await tester.tap(find.text('Select all'));
        await tester.pumpAndSettle();
        expect(service.data.inkReview.every((e) => e.checked), true);
        await tester.tap(find.byType(Checkbox).last);
        await tester.pumpAndSettle();
        expect(find.text('Save selected'), findsOneWidget);
        await tester.ensureVisible(find.byTooltip('Delete review row 2'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Delete review row 2'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(service.data.inkReview.length, 2);
        await tester.ensureVisible(find.byTooltip('Delete review row 2'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Delete review row 2'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Remove draft'));
        await tester.pumpAndSettle();
        expect(service.data.inkReview.length, 1);
        expect(service.data.strokes.length, 2);
        await tester.tap(find.text('Save all'));
        await tester.pumpAndSettle();
        expect(service.data.items.single.title, 'Call plumber');
        expect(service.data.strokes.length, 2);
        expect(service.data.inkReview.single.added, true);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
