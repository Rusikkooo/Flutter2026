import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/storage/secure_store.dart';

/// Debug-only proof that a token exists — copied, never printed or logged.
/// `kDebugMode` is a compile-time constant, so release builds do not even
/// contain this button.
class CopyTokenButton extends StatelessWidget {
  const CopyTokenButton({super.key});

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final token = await context.read<SecureStore>().readToken();
    if (token != null) {
      await Clipboard.setData(ClipboardData(text: token));
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            token == null ? 'No token stored' : 'Token copied to clipboard',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      key: const Key('copy-token'),
      onPressed: () => unawaited(_copy(context)),
      icon: const Icon(Icons.copy),
      label: const Text('Copy token to clipboard (debug)'),
    );
  }
}
