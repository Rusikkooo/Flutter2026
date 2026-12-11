import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import 'generic_error_view.dart';
import 'offline_view.dart';
import 'request_error_view.dart';
import 'server_error_view.dart';

/// One view per [ApiException]. The switch is exhaustive: a new subtype in
/// the sealed hierarchy will not compile until it gets a view here.
class UsersErrorView extends StatelessWidget {
  const UsersErrorView({required this.error, required this.onRetry, super.key});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (error) {
      NoConnectionException() => OfflineView(onRetry: onRetry),
      NotFoundException() ||
      UnauthorizedException() => RequestErrorView(onRetry: onRetry),
      ServerException(:final status) => ServerErrorView(
        status: status,
        onRetry: onRetry,
      ),
      BadResponseException() => const GenericErrorView(),
    };
  }
}
