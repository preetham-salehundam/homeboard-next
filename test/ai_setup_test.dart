import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeboard_flutter/ai_setup.dart';
import 'package:homeboard_flutter/domain.dart';

void main() {
  testWidgets(
    'Super VL settings keep the stored key and expose no experiments',
    (tester) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Map<String, dynamic>? saved;
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(AndroidBoardRepository.channel, (
            call,
          ) async {
            calls.add(call.method);
            if (call.method == 'aiStatus') {
              return {
                'configured': true,
                'enabled': true,
                'model': 'z-ai/glm-5.3:free',
              };
            }
            if (call.method == 'aiSave') {
              saved = Map<String, dynamic>.from(call.arguments);
              return {
                'configured': true,
                'enabled': true,
                'model': 'nvidia/nemotron-3.5-super-vl:free',
              };
            }
            expect(call.method, 'aiSecureInput');
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(AndroidBoardRepository.channel, null),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showAiSetup(context),
                child: const Text('Open setup'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open setup'));
      await tester.pumpAndSettle();
      expect(find.text('Nemotron 3.5 Super VL (free)'), findsOneWidget);
      expect(find.text('Compare models with dummy data'), findsNothing);
      expect(find.text('Check connection and limits'), findsNothing);
      await tester.tap(find.text('Save AI settings'));
      await tester.pumpAndSettle();
      expect(saved, {
        'secret': '',
        'model': 'nvidia/nemotron-3.5-super-vl:free',
        'enabled': true,
      });
      expect(calls, isNot(contains('aiExtract')));
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), null);
    },
  );
  test(
    'Unclassified HTTP429 does not claim the daily allowance is exhausted',
    () {
      final message = aiMessage(
        PlatformException(
          code: 'ai_http',
          message:
              'OpenRouter free-model limit reached. Try later or edit manually.',
          details: {'status': 429},
        ),
      );
      expect(message, contains('HTTP 429'));
      expect(message, contains('not identified'));
      expect(message, isNot(contains('free-model limit reached')));
    },
  );
  test('Upstream throttling and guardrail throttling have distinct advice', () {
    final upstream = aiMessage(
      PlatformException(
        code: 'ai_http',
        details: {
          'status': 429,
          'providerRateLimited': true,
          'retryAfterSeconds': 45,
        },
      ),
    );
    expect(upstream, contains('model provider'));
    expect(upstream, contains('45 seconds'));
    expect(upstream, isNot(contains('daily allowance')));
    final guardrail = aiMessage(
      PlatformException(
        code: 'ai_http',
        details: {
          'status': 429,
          'limitSource': 'openrouter_guardrail_rate_limit',
          'shouldRetry': false,
        },
      ),
    );
    expect(guardrail, contains('guardrail'));
    expect(guardrail, contains('Do not retry'));
  });
  test(
    'HTTP diagnostic output never echoes arbitrary provider text or metadata',
    () {
      final message = aiMessage(
        PlatformException(
          code: 'ai_http',
          message: 'SECRET_REDACTION_CANARY household text',
          details: {
            'status': 403,
            'raw': 'SECRET_REDACTION_CANARY',
            'limitSource': 'SECRET_REDACTION_CANARY',
          },
        ),
      );
      expect(message, contains('HTTP 403'));
      expect(message, isNot(contains('SECRET_REDACTION_CANARY')));
      expect(message, isNot(contains('household text')));
    },
  );
}
