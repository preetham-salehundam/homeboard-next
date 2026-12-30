import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeboard_flutter/app_updates.dart';
import 'package:homeboard_flutter/domain.dart';

void main() {
  final base = <String, dynamic>{
    'repository': '',
    'automatic': false,
    'installedVersion': '0.1.15',
    'installedCode': 18,
    'lastAttempt': 0,
    'lastSuccess': 0,
    'message': '',
    'canInstall': false,
    'ready': false,
  };
  test(
    'Quiet checks use the native opt-in gate and ignore network failures',
    () async {
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(AndroidBoardRepository.channel, (
            call,
          ) async {
            calls.add(call.method);
            expect(call.arguments, null);
            throw PlatformException(code: 'update_failed', message: 'Offline');
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(AndroidBoardRepository.channel, null),
      );
      await checkAppUpdatesQuietly();
      expect(calls, ['updatesAutoCheck']);
    },
  );
  testWidgets('A ready update launches Android installation only after a tap', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(AndroidBoardRepository.channel, (call) async {
          calls.add(call.method);
          expect(call.arguments, null);
          if (call.method == 'updatesStatus') {
            return {
              ...base,
              'repository': 'example/homeboard',
              'availableVersion': '0.1.16',
              'bytes': 1048576,
              'ready': true,
              'canInstall': true,
            };
          }
          expect(call.method, 'updatesInstall');
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(AndroidBoardRepository.channel, null),
    );
    await tester.pumpWidget(const MaterialApp(home: AppUpdatesPage()));
    await tester.pumpAndSettle();
    expect(calls, ['updatesStatus']);
    await tester.tap(find.text('Install update'));
    await tester.pumpAndSettle();
    expect(calls, ['updatesStatus', 'updatesInstall']);
    expect(tester.takeException(), null);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'Opening update settings never starts a network check or installation',
    (tester) async {
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(AndroidBoardRepository.channel, (
            call,
          ) async {
            calls.add(call.method);
            expect(call.method, 'updatesStatus');
            return base;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(AndroidBoardRepository.channel, null),
      );
      await tester.pumpWidget(const MaterialApp(home: AppUpdatesPage()));
      await tester.pumpAndSettle();
      expect(calls, ['updatesStatus']);
      expect(
        tester
            .widget<FilledButton>(
              find
                  .ancestor(
                    of: find.text('Check now'),
                    matching: find.byWidgetPredicate((w) => w is FilledButton),
                  )
                  .first,
            )
            .onPressed,
        null,
      );
      expect(find.textContaining('public GitHub repository'), findsWidgets);
      expect(find.text('Install update'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Source save is separate from checking and installer permission is explicit',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var config = Map<String, dynamic>.from(base);
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(AndroidBoardRepository.channel, (
            call,
          ) async {
            calls.add(call.method);
            if (call.method == 'updatesSave') {
              expect(call.arguments, {
                'repository': 'example/homeboard',
                'automatic': false,
              });
              config['repository'] = 'example/homeboard';
            }
            if (call.method == 'updatesCheck') {
              config.addAll({
                'availableVersion': '0.1.16',
                'notes': 'Small improvements',
                'bytes': 1048576,
              });
            }
            if (call.method == 'updatesDownload') {
              expect(call.arguments, null);
              config['ready'] = true;
            }
            if (call.method == 'updatesPermission') return null;
            expect(
              [
                'updatesStatus',
                'updatesSave',
                'updatesCheck',
                'updatesDownload',
              ].contains(call.method),
              true,
            );
            return config;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(AndroidBoardRepository.channel, null),
      );
      await tester.pumpWidget(const MaterialApp(home: AppUpdatesPage()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'example/homeboard');
      await tester.pump();
      await tester.tap(find.text('Save update settings'));
      await tester.pumpAndSettle();
      expect(calls, ['updatesStatus', 'updatesSave']);
      await tester.tap(find.text('Check now'));
      await tester.pumpAndSettle();
      expect(find.text('Version 0.1.16 is available'), findsOneWidget);
      await tester.tap(find.text('Download update'));
      await tester.pumpAndSettle();
      expect(calls.contains('updatesInstall'), false);
      await tester.tap(find.text('Allow update installation'));
      await tester.pumpAndSettle();
      expect(calls.last, 'updatesPermission');
      expect(find.text('Install update'), findsNothing);
      expect(tester.takeException(), null);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'Update failure stays visible and never turns into an up-to-date result',
    (tester) async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(AndroidBoardRepository.channel, (
            call,
          ) async {
            if (call.method == 'updatesStatus') {
              return {...base, 'repository': 'example/homeboard'};
            }
            expect(call.method, 'updatesCheck');
            throw PlatformException(
              code: 'update_failed',
              message: 'No public stable release found.',
            );
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(AndroidBoardRepository.channel, null),
      );
      await tester.pumpWidget(const MaterialApp(home: AppUpdatesPage()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Check now'));
      await tester.pumpAndSettle();
      expect(find.text('No public stable release found.'), findsOneWidget);
      expect(find.textContaining('up to date'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
