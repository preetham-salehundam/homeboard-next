import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'domain.dart';

/// Quiet opt-in check; native code enforces the 24-hour interval. No overlays,
/// downloads, installer launches, or household data, including in Photo Wall.
Future<void> checkAppUpdatesQuietly() async {
  try {
    await AndroidBoardRepository.channel.invokeMethod<dynamic>(
      'updatesAutoCheck',
    );
  } catch (_) {
    // A wall display keeps running offline. Details remain on the Updates page.
  }
}

class AppUpdatesPage extends StatefulWidget {
  final BoardService? service;
  const AppUpdatesPage({super.key, this.service});
  @override
  State<AppUpdatesPage> createState() => _AppUpdatesPageState();
}

class _AppUpdatesPageState extends State<AppUpdatesPage>
    with WidgetsBindingObserver {
  final repository = TextEditingController();
  Map<String, dynamic>? config;
  bool automatic = false, busy = false;
  String? error, progress;
  bool get dirty =>
      config != null &&
      (repository.text.trim() != config!['repository'] ||
          automatic != config!['automatic']);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    perform('updatesStatus', loadFields: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    repository.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !busy) perform('updatesStatus');
  }

  Future<void> perform(
    String method, {
    Map<String, dynamic>? args,
    bool loadFields = false,
  }) async {
    if (busy) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      busy = true;
      error = null;
      progress = switch (method) {
        'updatesCheck' => 'Checking GitHub releases…',
        'updatesDownload' => 'Downloading and checking the update…',
        'updatesInstall' =>
          'Checking the downloaded APK and opening Android’s installer…',
        _ => null,
      };
    });
    try {
      if (method == 'updatesInstall' && widget.service?.busy == true) {
        throw StateError(
          'Wait for the board save to finish before installing an update.',
        );
      }
      final value = await AndroidBoardRepository.channel
          .invokeMapMethod<String, dynamic>(method, args)
          .timeout(Duration(seconds: method == 'updatesDownload' ? 240 : 90));
      if (!mounted) return;
      if (value != null) {
        config = value;
        if (loadFields || method == 'updatesSave') {
          repository.text = value['repository'] as String? ?? '';
          automatic = value['automatic'] == true;
        }
      }
    } catch (e) {
      if (mounted) {
        error = e is PlatformException
            ? e.message ?? 'Update unavailable. Try again later.'
            : e is StateError
            ? e.message.toString()
            : 'Update operation timed out or could not finish. Your installed app is kept.';
      }
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
          progress = null;
        });
      }
    }
  }

  Future<void> allowInstall() async {
    try {
      await AndroidBoardRepository.channel.invokeMethod<void>(
        'updatesPermission',
      );
    } catch (e) {
      if (mounted) {
        setState(
          () => error = e is PlatformException
              ? e.message
              : 'Android install settings are unavailable.',
        );
      }
    }
  }

  Future<void> cancelDownload() async {
    try {
      await AndroidBoardRepository.channel.invokeMethod<void>(
        'updatesCancelDownload',
      );
      if (mounted) setState(() => progress = 'Canceling download…');
    } catch (_) {
      if (mounted) {
        setState(
          () => error =
              'Could not cancel the download yet. Your installed app is kept.',
        );
      }
    }
  }

  String checkedAt(int milliseconds) {
    final date = DateTime.fromMillisecondsSinceEpoch(milliseconds);
    return '${MaterialLocalizations.of(context).formatFullDate(date)} · ${TimeOfDay.fromDateTime(date).format(context)}';
  }

  @override
  Widget build(BuildContext context) {
    final current = config;
    final savedRepo = current?['repository'] as String? ?? '';
    final available = current?['availableVersion'] as String?;
    final ready = current?['ready'] == true;
    final canInstall = current?['canInstall'] == true;
    final lastSuccess = current?['lastSuccess'] as int? ?? 0;
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(title: const Text('App updates')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'Installed ${current?['installedVersion'] ?? '…'}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Get new HomeBoard versions from public GitHub releases. Android asks before installing; your board stays on this device.',
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: repository,
                  enabled: !busy,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Public GitHub repository',
                    hintText: 'owner/homeboard-next',
                    border: OutlineInputBorder(),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Check daily while HomeBoard is running'),
                  subtitle: const Text(
                    'Checks quietly, including in Photo Wall. Downloads and installation always need your approval.',
                  ),
                  value: automatic,
                  onChanged: busy
                      ? null
                      : (value) => setState(() => automatic = value),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton(
                    onPressed: busy || !dirty
                        ? null
                        : () => perform(
                            'updatesSave',
                            args: {
                              'repository': repository.text.trim(),
                              'automatic': automatic,
                            },
                          ),
                    child: const Text('Save update settings'),
                  ),
                ),
                if (savedRepo.isEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Add your public GitHub repository after creating it. A published release and signed APK are needed before an update can be downloaded.',
                  ),
                ],
                if (dirty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Save the repository settings before checking for updates.',
                    ),
                  ),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.icon(
                    onPressed: busy || dirty || savedRepo.isEmpty
                        ? null
                        : () => perform('updatesCheck'),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Check now'),
                  ),
                ),
                if (lastSuccess > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      'Last successful check: ${checkedAt(lastSuccess)}',
                    ),
                  ),
                if (error != null ||
                    (current?['message'] as String? ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(error ?? current!['message'] as String),
                  ),
                if (busy) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(),
                  if (progress != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(progress!),
                    ),
                  if (progress?.contains('download') == true ||
                      progress?.startsWith('Downloading') == true)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: cancelDownload,
                        child: const Text('Cancel download'),
                      ),
                    ),
                ],
                if (available != null) ...[
                  const Divider(height: 32),
                  Text(
                    'Version $available is available',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${((current?['bytes'] as num? ?? 0) / 1048576).toStringAsFixed(1)} MB',
                  ),
                  if ((current?['notes'] as String? ?? '').isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(current!['notes'] as String),
                    ),
                  if (!ready)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton(
                        onPressed: busy || dirty
                            ? null
                            : () => perform('updatesDownload'),
                        child: const Text('Download update'),
                      ),
                    ),
                  if (ready) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        'Download checked. Android will verify the APK signature and ask before installing.',
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton(
                        onPressed: busy || dirty
                            ? null
                            : canInstall
                            ? () => perform('updatesInstall')
                            : allowInstall,
                        child: Text(
                          canInstall
                              ? 'Install update'
                              : 'Allow update installation',
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
