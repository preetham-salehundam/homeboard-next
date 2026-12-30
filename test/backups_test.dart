import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeboard_flutter/domain.dart';
import 'package:homeboard_flutter/backups.dart';

class BackupRepo implements BoardRepository {
  BoardData data = BoardData();
  bool fail = false;
  @override
  Future<BoardData> load() async => data;
  @override
  Future<void> save(BoardData next, int revision) async {
    if (fail) throw StateError('Disk full');
    expect(revision, data.revision);
    data = next;
  }
}

void main() {
  testWidgets(
    'Folder cancellation exports nothing and never changes the board',
    (tester) async {
      final service = BoardService(BackupRepo());
      await service.initialize();
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(AndroidBoardRepository.channel, (
            call,
          ) async {
            calls.add(call.method);
            if (call.method == 'backupStatus') {
              return {
                'configured': false,
                'automatic': true,
                'lastBackup': 0,
                'error': '',
              };
            }
            expect(call.method, 'backupFolder');
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(AndroidBoardRepository.channel, null),
      );
      await tester.pumpWidget(MaterialApp(home: BackupsPage(service: service)));
      await tester.pumpAndSettle();
      expect(calls, ['backupStatus']);
      await tester.tap(find.text('Choose backup folder'));
      await tester.pumpAndSettle();
      expect(calls.contains('backupNow'), false);
      expect(service.data.revision, 0);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Manual backup exports only the current snapshot without mutation or upload',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = BoardService(BackupRepo());
      await service.initialize();
      await service.saveItem('note', 'Fictional backup fixture');
      final revision = service.data.revision;
      int exports = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(AndroidBoardRepository.channel, (
            call,
          ) async {
            if (call.method == 'backupNow') {
              exports++;
              expect(call.arguments['kind'], 'manual');
              final raw = jsonDecode(call.arguments['json']);
              expect(raw['items'].single['title'], 'Fictional backup fixture');
              expect(raw.keys, isNot(contains('apiKey')));
            } else {
              expect(call.method, 'backupStatus');
            }
            return {
              'configured': true,
              'automatic': true,
              'folder': 'Test folder',
              'lastBackup': 0,
              'error': '',
            };
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(AndroidBoardRepository.channel, null),
      );
      await tester.pumpWidget(MaterialApp(home: BackupsPage(service: service)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Back up now'));
      await tester.pumpAndSettle();
      expect(exports, 1);
      expect(service.data.revision, revision);
      expect(
        find.text('Backup written and read-back verified.'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Canceling restore discards staged photos without replacing current data',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final service = BoardService(BackupRepo());
      await service.initialize();
      await service.saveItem('note', 'Current fixture');
      final revision = service.data.revision;
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(AndroidBoardRepository.channel, (
            call,
          ) async {
            calls.add(call.method);
            if (call.method == 'backupRestoreFile') {
              return {
                'json': jsonEncode(BoardData().toJson()),
                'token': 'stage-fixture',
              };
            }
            if (call.method == 'backupFinishRestore') {
              expect(call.arguments, {'token': 'stage-fixture', 'keep': false});
              return null;
            }
            expect(call.method, 'backupStatus');
            return {
              'configured': true,
              'automatic': true,
              'folder': 'Test folder',
              'lastBackup': 0,
              'error': '',
            };
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(AndroidBoardRepository.channel, null),
      );
      await tester.pumpWidget(MaterialApp(home: BackupsPage(service: service)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Restore backup'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(calls.contains('backupNow'), false);
      expect(calls.contains('backupFinishRestore'), true);
      expect(service.data.revision, revision);
      expect(service.data.items.single.title, 'Current fixture');
      await tester.pumpWidget(const SizedBox());
    },
  );
  test(
    'Restore rebases revision atomically, preserves privacy, supports undo and fails safely',
    () async {
      final repo = BackupRepo();
      final service = BoardService(repo);
      await service.initialize();
      await service.saveItem('note', 'Current note');
      final before = service.data;
      final imported = validateBackupData(
        jsonEncode(
          BoardData(
            revision: 999,
            items: [
              BoardItem(id: 'restored', title: 'Backup note', kind: 'note'),
            ],
            photoWall: true,
          ).toJson(),
        ),
      );
      repo.fail = true;
      await expectLater(
        service.restoreBackup(imported, expectedRevision: before.revision),
        throwsStateError,
      );
      expect(identical(service.data, before), true);
      repo.fail = false;
      await service.restoreBackup(imported, expectedRevision: before.revision);
      expect(service.data.revision, before.revision + 1);
      expect(service.data.photoWall, true);
      expect(service.data.items.single.title, 'Backup note');
      await service.undo();
      expect(service.data.items.single.title, 'Current note');
      await expectLater(
        service.restoreBackup(imported, expectedRevision: 0),
        throwsStateError,
      );
    },
  );
  test(
    'Malformed backup records, duplicate identities and invalid layouts are rejected',
    () {
      final base = BoardData().toJson();
      expect(
        () => validateBackupData(jsonEncode({...base, 'schema': 2})),
        throwsA(anything),
      );
      expect(
        () => validateBackupData(
          jsonEncode({...base, 'apiKey': 'must-not-be-accepted'}),
        ),
        throwsA(anything),
      );
      expect(
        () => validateBackupData(jsonEncode({...base, 'palette': 'unknown'})),
        throwsA(anything),
      );
      expect(
        () => validateBackupData(
          jsonEncode({
            ...base,
            'items': [
              BoardItem(id: 'same', title: 'A', kind: 'note').toJson(),
              BoardItem(id: 'same', title: 'B', kind: 'note').toJson(),
            ],
          }),
        ),
        throwsA(anything),
      );
      expect(
        () => validateBackupData(
          jsonEncode({
            ...base,
            'events': [
              Appointment(
                id: 'a',
                title: 'Invalid',
                date: '2026-02-30',
                start: 1080,
                end: 1000,
              ).toJson(),
            ],
          }),
        ),
        throwsA(anything),
      );
      expect(
        () => validateBackupData(
          jsonEncode({
            ...base,
            'layouts': {
              'landscape': [Placement('today', 0, 0, 99, 99).toJson()],
            },
          }),
        ),
        throwsA(anything),
      );
    },
  );
}
