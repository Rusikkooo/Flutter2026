import 'package:flutter/material.dart';

/// Shown above the list only when it came from the saved file.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({required this.onRetry, super.key});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return MaterialBanner(
      key: const Key('stale-banner'),
      backgroundColor: colors.tertiaryContainer,
      leading: Icon(Icons.cloud_off, color: colors.onTertiaryContainer),
      content: Text(
        'Saved data · no connection',
        style: TextStyle(color: colors.onTertiaryContainer),
      ),
      actions: [TextButton(onPressed: onRetry, child: const Text('Retry'))],
    );
  }
}
