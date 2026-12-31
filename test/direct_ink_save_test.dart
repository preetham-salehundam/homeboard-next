import 'package:flutter_test/flutter_test.dart';
import 'package:homeboard_flutter/domain.dart';
import 'ink_review_test.dart' show ReviewRepository, line;

void main() {
  test(
    'Explicit validated grocery save is atomic, receipt-protected and undoable without changing ink',
    () async {
      final repo = ReviewRepository()
        ..data = BoardData(strokes: [line('a', 10, 20)]);
      final s = BoardService(repo);
      await s.initialize();
      final proposal = InkReviewEntry(
        id: 'p',
        rawText: 'milk, beer',
        kind: 'grocery',
        title: 'Groceries',
        groceries: ['milk', 'beer'],
        strokeIds: ['a'],
      );
      await s.saveInkReview([proposal]);
      await expectLater(s.commitInkReview(['p']), throwsArgumentError);
      repo.fail = true;
      await expectLater(
        s.commitInkReview(['p'], acceptValidatedGroceries: true),
        throwsStateError,
      );
      expect(s.data.items, isEmpty);
      expect(s.data.inkReview.single.added, false);
      repo.fail = false;
      expect(await s.commitInkReview(['p'], acceptValidatedGroceries: true), 2);
      expect(s.data.items.map((e) => e.title), ['milk', 'beer']);
      expect(s.data.strokes.single.id, 'a');
      await expectLater(
        s.commitInkReview(['p'], acceptValidatedGroceries: true),
        throwsStateError,
      );
      await s.undo();
      expect(s.data.items, isEmpty);
      expect(s.data.inkReview.single.itemsReviewed, false);
    },
  );
  test(
    'Validated grocery save permission does not bypass invalid grocery or missing appointment fields',
    () async {
      final repo = ReviewRepository()
        ..data = BoardData(strokes: [line('a', 10, 20)]);
      final s = BoardService(repo);
      await s.initialize();
      await s.saveInkReview([
        InkReviewEntry(
          id: 'p',
          rawText: 'shopping',
          kind: 'grocery',
          title: 'Groceries',
          groceries: [],
          strokeIds: ['a'],
        ),
        InkReviewEntry(
          id: 'e',
          rawText: 'Dinner',
          kind: 'event',
          title: 'Dinner',
          strokeIds: ['a'],
        ),
      ]);
      for (final id in ['p', 'e']) {
        await expectLater(
          s.commitInkReview([id], acceptValidatedGroceries: true),
          throwsArgumentError,
        );
      }
      expect(s.data.items, isEmpty);
      expect(s.data.events, isEmpty);
    },
  );
}
