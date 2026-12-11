import 'package:flutter/material.dart';

/// Owns its TextEditingController, so the controller is disposed together
/// with the dialog — not while the closing animation still uses it.
/// Pops the typed text, or `null` on Cancel.
class DevHostDialog extends StatefulWidget {
  const DevHostDialog({this.initial, super.key});

  final String? initial;

  @override
  State<DevHostDialog> createState() => _DevHostDialogState();
}

class _DevHostDialogState extends State<DevHostDialog> {
  late final _controller = TextEditingController(text: widget.initial ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('API host (debug only)'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'jsonplaceholder.typicode.com',
          helperText: 'Empty = the host from --dart-define',
        ),
      ), // TextField
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ), // TextButton
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Save'),
        ), // FilledButton
      ],
    ); // AlertDialog
  }
}
