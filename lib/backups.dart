import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'domain.dart';

Future<void> backupQuietly() async {
  try {
    await AndroidBoardRepository.channel.invokeMethod<dynamic>('backupDaily');
  } catch (_) {
    /* Folder/USB failures stay on Backups page. */
  }
}

class BackupsPage extends StatefulWidget {
  final BoardService service;
  const BackupsPage({super.key, required this.service});
  @override
  State<BackupsPage> createState() => _BackupsPageState();
}

class _BackupsPageState extends State<BackupsPage> {
  Map<String, dynamic>? status;
  bool busy = false;
  String? message;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<Map<String, dynamic>?> call(
    String method, [
    Map<String, dynamic>? args,
  ]) => AndroidBoardRepository.channel.invokeMapMethod<String, dynamic>(
    method,
    args,
  );
  Future<void> load() async {
    try {
      final value = await call('backupStatus');
      if (mounted) setState(() => status = value);
    } catch (_) {
      if (mounted) {
        setState(
          () => message =
              'Backup settings could not be read. Current data is kept.',
        );
      }
    }
  }

  String snapshot() {
    if (!widget.service.ready || widget.service.busy || widget.service.preview) {
      throw StateError(
        'Wait for saving to finish and leave sample preview first.',
      );
    }
    final json = jsonEncode(widget.service.data.toJson());
    validateBackupData(json);
    return json;
  }

  Future<void> action(Future<void> Function() operation) async {
    if (busy) return;
    setState(() {
      busy = true;
      message = null;
    });
    try {
      await operation();
    } catch (e) {
      if (mounted) {
        setState(
          () => message = e is StateError
              ? e.message.toString()
              : e is PlatformException
              ? e.message ?? 'Backup operation failed. Current data is kept.'
              : 'Backup could not be read or completed. Current data is kept.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
        await load();
      }
    }
  }

  Future<void> make() => action(() async {
    final result = await call('backupNow', {
      'kind': 'manual',
      'json': snapshot(),
    });
    if (mounted) {
      setState(() {
        status = result;
        message = 'Backup written and read-back verified.';
      });
    }
  });
  Future<void> choose() => action(() async {
    final result = await call('backupFolder');
    if (result == null) return;
    if (mounted) setState(() => status = result);
    final saved = await call('backupNow', {
      'kind': 'manual',
      'json': snapshot(),
    });
    if (mounted) {
      setState(() {
        status = saved;
        message =
            'Folder selected. First backup written and read-back verified.';
      });
    }
  });
  Future<void> restore() => action(() async {
    final revision = widget.service.data.revision;
    final result = await call('backupRestoreFile');
    if (result == null) return;
    final token = result['token'] as String;
    bool kept = false;
    try {
      final data = validateBackupData(result['json'] as String);
      if (!mounted) return;
      final yes = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Replace this board with the backup?'),
          content: Text(
            '${data.events.length} appointments, ${data.items.length} list items/notes, ${data.strokes.length} strokes and ${data.photos.length} photos.\n\nYour current board will be backed up first. This replaces current board content and layouts. The API key is not changed.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Back up current & restore'),
            ),
          ],
        ),
      );
      if (yes != true || !mounted) return;
      if (widget.service.data.revision != revision) {
        throw StateError('The board changed. Choose the backup again.');
      }
      await call('backupNow', {'kind': 'before-restore', 'json': snapshot()});
      await widget.service.restoreBackup(data, expectedRevision: revision);
      kept = true;
      if (mounted) {
        setState(
          () => message =
              'Backup restored. The previous board was backed up first.',
        );
      }
    } finally {
      try {
        await call('backupFinishRestore', {'token': token, 'keep': kept});
      } catch (_) {
        /* Never undo an already successful durable restore due to cleanup. */
      }
    }
  });
  @override
  Widget build(BuildContext context) {
    final configured = status?['configured'] == true;
    final when = status?['lastBackup'] as int? ?? 0;
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(title: const Text('Backups')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'Keep a copy outside the app',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Back up appointments, lists, notes, original handwriting, review drafts, photos and saved layouts. Choose a folder on this display or a USB drive; exported files survive an uninstall.',
                ),
                const SizedBox(height: 12),
                const Text(
                  'Backup files contain private household data and are not password-encrypted. Keep the folder private. API keys and Android permissions are excluded; re-enter the key after reinstalling.',
                ),
                const SizedBox(height: 24),
                Text(
                  configured
                      ? 'Folder: ${status?['folder']}'
                      : 'No backup folder selected.',
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : choose,
                    icon: const Icon(Icons.folder_open_outlined),
                    label: Text(
                      configured
                          ? 'Change backup folder'
                          : 'Choose backup folder',
                    ),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Daily backups while HomeBoard is running'),
                  subtitle: const Text(
                    'Keeps 14 daily snapshots. A verified backup is also required before app updates and restores.',
                  ),
                  value: status?['automatic'] != false,
                  onChanged: busy || !configured
                      ? null
                      : (value) => action(() async {
                          status = await call('backupAutomatic', {
                            'enabled': value,
                          });
                        }),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton.icon(
                      onPressed: busy || !configured ? null : make,
                      icon: const Icon(Icons.backup_outlined),
                      label: const Text('Back up now'),
                    ),
                    OutlinedButton.icon(
                      onPressed: busy || !configured ? null : restore,
                      icon: const Icon(Icons.restore_outlined),
                      label: const Text('Restore backup'),
                    ),
                  ],
                ),
                if (when > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      'Last verified backup: ${DateTime.fromMillisecondsSinceEpoch(when).toLocal().toString().split('.').first}\n${status?['lastFile'] ?? ''}',
                    ),
                  ),
                if (message != null ||
                    (status?['error'] as String? ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(message ?? status!['error'] as String),
                  ),
                if (busy) ...[
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(),
                  const Text(
                    'Keep the USB drive connected until this finishes.',
                  ),
                ],
                const SizedBox(height: 20),
                const Text(
                  'Manual backups are kept until you delete them. The app keeps the last 5 pre-update and 5 pre-restore snapshots it created. No backup is uploaded to GitHub or copied to the Mac.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
