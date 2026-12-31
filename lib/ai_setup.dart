import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'domain.dart';

const kimiModel = 'moonshotai/kimi-k3.2-flash';
const kimiName = 'Kimi K3.2 Flash';

Future<Map<String, dynamic>> aiStatus() async => Map<String, dynamic>.from(
  await AndroidBoardRepository.channel.invokeMapMethod<String, dynamic>(
        'aiStatus',
      ) ??
      {},
);

Future<Map<String, dynamic>> extractWithKimi(
  List<String> texts,
  DateTime now,
) async {
  if (texts.isEmpty ||
      texts.length > 32 ||
      texts.any((t) => t.trim().isEmpty) ||
      texts.fold<int>(0, (n, t) => n + t.length) > 8000) {
    throw const FormatException(
      'Choose up to 32 readable passages, at most 8000 characters.',
    );
  }
  FocusManager.instance.primaryFocus?.unfocus();
  final value = await AndroidBoardRepository.channel
      .invokeMethod<String>('aiExtract', {
        'texts': texts,
        'localDate': dayKey(now),
        'offsetMinutes': now.timeZoneOffset.inMinutes,
        'localTimeMinutes': now.hour * 60 + now.minute,
      })
      .timeout(const Duration(seconds: 90));
  final decoded = jsonDecode(value ?? '');
  if (decoded is! Map) throw const FormatException('Invalid AI response.');
  return Map<String, dynamic>.from(decoded);
}

Future<Map<String, dynamic>> extractImageWithKimi(
  Uint8List png,
  DateTime now,
) async {
  if (png.isEmpty || png.length > 3145728) {
    throw const FormatException('Choose a smaller handwriting image.');
  }
  FocusManager.instance.primaryFocus?.unfocus();
  final value = await AndroidBoardRepository.channel
      .invokeMethod<String>('aiExtractImage', {
        'png': png,
        'localDate': dayKey(now),
        'offsetMinutes': now.timeZoneOffset.inMinutes,
        'localTimeMinutes': now.hour * 60 + now.minute,
      })
      .timeout(const Duration(seconds: 90));
  final decoded = jsonDecode(value ?? '');
  if (decoded is! Map) throw const FormatException('Invalid image response.');
  return Map<String, dynamic>.from(decoded);
}

String aiMessage(Object error) {
  if (error is FormatException && error.message.startsWith('Passage ')) {
    return '${error.message} Your local drafts are kept.';
  }
  if (error is PlatformException && error.code == 'ai_http') {
    final d = error.details is Map ? error.details as Map : const {};
    final status = d['status'];
    final code = status is int && status >= 100 && status <= 599
        ? 'HTTP $status'
        : 'HTTP error';
    final source = d['limitSource'];
    String reason;
    if (status == 429) {
      reason = switch (source) {
        'openrouter_guardrail_rate_limit' =>
          'Your OpenRouter guardrail capacity limit blocked the request.',
        'openrouter_new_account' =>
          'OpenRouter applied a new-account rate restriction.',
        _ =>
          d['providerRateLimited'] == true
              ? 'The model provider is rate limiting this request.'
              : d['dailyRateLimited'] == true
              ? 'OpenRouter reports a daily request limit.'
              : 'OpenRouter rate limited the request; the cause was not identified.',
      };
    } else {
      reason = switch (status) {
        401 => 'OpenRouter rejected the API key.',
        402 => 'OpenRouter rejected the request because of credit limits.',
        403 =>
          'OpenRouter blocked the request. Check the model allowlist and account policy.',
        400 => 'OpenRouter rejected the request parameters.',
        503 => 'The OpenRouter service is currently unavailable.',
        _ => 'OpenRouter could not complete the request.',
      };
    }
    final seconds = d['retryAfterSeconds'];
    final advice = d['shouldRetry'] == false
        ? ' Do not retry unchanged; inspect the configured limit.'
        : seconds is int && seconds > 0 && seconds <= 86400
        ? ' Retry after at least $seconds seconds.'
        : '';
    return '$code: $reason$advice Your drafts are kept.';
  }
  return error is PlatformException
      ? error.message ?? 'OpenRouter unavailable. Your drafts are kept.'
      : 'OpenRouter could not return a complete draft. Your local drafts are kept.';
}

Future<void> showAiSetup(BuildContext context) async {
  try {
    final config = await aiStatus();
    if (!context.mounted) return;
    await AndroidBoardRepository.channel.invokeMethod('aiSecureInput', {
      'enabled': true,
    });
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => _AiSetup(config: config),
    );
  } on PlatformException catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Secure AI settings unavailable. Manual review remains available.',
          ),
        ),
      );
    }
  } finally {
    try {
      await AndroidBoardRepository.channel.invokeMethod('aiSecureInput', {
        'enabled': false,
      });
    } catch (_) {}
  }
}

class _AiSetup extends StatefulWidget {
  final Map<String, dynamic> config;
  const _AiSetup({required this.config});
  @override
  State<_AiSetup> createState() => _AiSetupState();
}

class _AiSetupState extends State<_AiSetup> {
  final secret = TextEditingController();
  late bool enabled, configured;
  bool busy = false;
  String? message;
  @override
  void initState() {
    super.initState();
    enabled = widget.config['enabled'] == true;
    configured = widget.config['configured'] == true;
  }

  @override
  void dispose() {
    secret.dispose();
    super.dispose();
  }

  Future<void> perform(String method, [Map<String, dynamic>? args]) async {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => busy = true);
    try {
      final result = await AndroidBoardRepository.channel
          .invokeMapMethod<String, dynamic>(method, args);
      if (!mounted) return;
      setState(() {
        configured = result?['configured'] == true;
        enabled = result?['enabled'] == true;
        secret.clear();
        message = method == 'aiClear'
            ? 'Key removed. AI is off.'
            : 'Settings saved. Smart review sends cropped handwriting images directly; ready items save automatically; incomplete items stay as drafts.';
      });
    } catch (e) {
      if (mounted) setState(() => message = aiMessage(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: AlertDialog(
      title: const Text('OpenRouter setup'),
      content: SizedBox(
        width: 680,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Your personal key stays encrypted on this device. It is not included in the APK. Only recognized text and local date context are sent when you use AI review; original ink stays here.',
              ),
              const SizedBox(height: 16),
              Text(
                configured
                    ? 'A key is stored. Leave blank to keep it.'
                    : 'No key stored. Enter your dedicated OpenRouter key.',
              ),
              const SizedBox(height: 10),
              TextField(
                controller: secret,
                enabled: !busy,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                enableIMEPersonalizedLearning: false,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
                decoration: const InputDecoration(
                  labelText: 'OpenRouter API key',
                  hintText: 'Enter on this display',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.auto_awesome_outlined),
                title: Text(kimiName),
                subtitle: Text(
                  'Kimi reads a cropped image of your handwriting and returns reviewable actions. Missing duration defaults to 60 minutes; an undated start uses its next occurrence. ML Kit remains available when smart review is off.',
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Use OpenRouter for smart review'),
                subtitle: const Text(
                  'Review handwriting and Organize send cropped handwriting images directly to Kimi through OpenRouter. Extract fields sends the edited text. Your original strokes remain here; requests are processed by the provider.',
                ),
                value: enabled,
                onChanged: busy ? null : (v) => setState(() => enabled = v),
              ),
              const Text(
                'Only Kimi K3.2 Flash is used, with Low reasoning. Paid requests are capped at \$0.30/M input and \$1.20/M output tokens; no model fallback or add-ons. Use a dedicated key with a matching model allowlist. HomeBoard caps requests at 40 per UTC day and 5 per minute; provider limits can be lower. Structurally valid, complete items save automatically after reading; Undo is available. Missing or invalid details stay as drafts.',
              ),
              const SizedBox(height: 12),
              if (message != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(message!),
                ),
              if (busy) const LinearProgressIndicator(),
            ],
          ),
        ),
      ),
      actions: [
        if (configured)
          TextButton(
            onPressed: busy
                ? null
                : () async {
                    final yes = await showDialog<bool>(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: const Text('Remove the OpenRouter key?'),
                        content: const Text(
                          'This removes the stored key from this device. Revoke it separately in OpenRouter if needed.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(c, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(c, true),
                            child: const Text('Remove key'),
                          ),
                        ],
                      ),
                    );
                    if (yes == true) await perform('aiClear');
                  },
            child: const Text('Remove key'),
          ),
        TextButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        FilledButton(
          onPressed: busy
              ? null
              : () => perform('aiSave', {
                  'secret': secret.text,
                  'model': kimiModel,
                  'enabled': enabled,
                }),
          child: const Text('Save AI settings'),
        ),
      ],
    ),
  );
}
