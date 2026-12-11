import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/ui/show_app_dialog.dart';
import 'dev_host_dialog.dart';

/// Debug builds only (the caller wraps it in `if (kDebugMode)`): lets a
/// tester point the app at another API host without a rebuild. It is saved
/// in shared_preferences and used from the next start of the app.
class DevHostTile extends StatelessWidget {
  const DevHostTile({required this.host, required this.onChanged, super.key});

  /// `null` means "the host baked in with --dart-define".
  final String? host;
  final Future<void> Function(String? host) onChanged;

  Future<void> _edit(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final picked = await showAppDialog<String>(
      context: context,
      builder: (_) => DevHostDialog(initial: host),
    );
    if (picked == null) return; // Cancel
    await onChanged(picked);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Restart the app to use the new host')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: const Key('dev-host'),
      leading: const Icon(Icons.developer_mode),
      title: const Text('Developer: API host'),
      subtitle: Text(host ?? 'default (--dart-define)'),
      onTap: () => unawaited(_edit(context)),
    ); // ListTile
  }
}
