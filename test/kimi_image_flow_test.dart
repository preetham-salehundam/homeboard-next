import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeboard_flutter/domain.dart';
import 'package:homeboard_flutter/ink_editor.dart';
import 'package:homeboard_flutter/main.dart';
import 'ink_image_test.dart' show response, ink;

class MemoryBoard implements BoardRepository {
  BoardData data = BoardData();
  @override
  Future<BoardData> load() async => data;
  @override
  Future<void> save(BoardData next, int expected) async {
    if (data.revision != expected) throw StateError('revision');
    data = next;
  }
}

Future<void> until(WidgetTester tester, bool Function() ready) async {
  for (int i = 0; i < 40 && !ready(); i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
  expect(ready(), true);
}

void main() {
  testWidgets(
    'Cancel ignores late cloud image answer and retains pending batch/ink without creating records',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = MemoryBoard()..data = BoardData(strokes: ink);
      final service = BoardService(repo);
      await service.initialize();
      final reply = Completer<String>();
      int requests = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(AndroidBoardRepository.channel, (
            call,
          ) async {
            if (call.method == 'aiStatus') {
              return {'configured': true, 'enabled': true};
            }
            if (call.method == 'aiExtractImage') {
              requests++;
              return reply.future;
            }
            throw StateError('unexpected ${call.method}');
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(AndroidBoardRepository.channel, null),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: boardTheme('night'),
          home: InkEditor(
            service: service,
            imageRenderer: (_) async =>
                Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]),
          ),
        ),
      );
      await tester.tap(find.text('Review handwriting'));
      await until(tester, () => requests == 1);
      await tester.tap(find.text('Stop review'));
      await tester.pump();
      reply.complete(jsonEncode(response()));
      await tester.pumpAndSettle();
      expect(service.data.strokes.single.id, 'original');
      expect(
        service.data.inkReview.single.title,
        'Handwriting awaiting review',
      );
      expect(service.data.inkReview.single.rawText, isEmpty);
      expect(service.data.events, isEmpty);
      expect(service.data.items, isEmpty);
      expect(requests, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Partial selection cannot re-read shared image batch and duplicate other pending rows',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = MemoryBoard()
        ..data = BoardData(
          strokes: ink,
          inkReview: [
            InkReviewEntry(
              id: 'a',
              rawText: 'Task one',
              title: 'Task one',
              kind: 'task',
              strokeIds: ['original'],
            ),
            InkReviewEntry(
              id: 'b',
              rawText: 'Task two',
              title: 'Task two',
              kind: 'task',
              strokeIds: ['original'],
            ),
          ],
        );
      final service = BoardService(repo);
      await service.initialize();
      int calls = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(AndroidBoardRepository.channel, (
            call,
          ) async {
            calls++;
            throw StateError('No network for partial batch');
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(AndroidBoardRepository.channel, null),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: boardTheme('night'),
          home: InkEditor(service: service),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Organize with Kimi'));
      await tester.pumpAndSettle();
      expect(calls, 0);
      expect(service.data.inkReview.length, 2);
      expect(find.textContaining('share an image batch'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
