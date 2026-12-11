import 'package:flutter/material.dart';

import 'error_message.dart';

class RequestErrorView extends StatelessWidget {
  const RequestErrorView({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ErrorMessage(
      message: 'The requested users could not be loaded',
      onRetry: onRetry,
    );
  }
}
