import 'package:flutter/material.dart';

import 'error_message.dart';

class ServerErrorView extends StatelessWidget {
  const ServerErrorView({
    required this.status,
    required this.onRetry,
    super.key,
  });

  final int status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ErrorMessage(message: 'Server error ($status)', onRetry: onRetry);
  }
}
