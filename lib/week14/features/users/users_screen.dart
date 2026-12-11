import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';
import 'users_model.dart';
import 'widgets/city_filter_row.dart';
import 'widgets/empty_users_view.dart';
import 'widgets/loading_view.dart';
import 'widgets/offline_banner.dart';
import 'widgets/user_list.dart';
import 'widgets/users_app_bar.dart';
import 'widgets/users_error_view.dart';

/// Watches two models and decides which state to show. Every piece of the
/// screen is its own widget in `widgets/` — this build only wires them.
class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final settings = context.watch<SettingsModel>();
    final city = settings.city;
    final visible = city == null
        ? model.items
        : [
            for (final u in model.items)
              if (u.address.city == city) u,
          ];
    final error = model.error;

    return Scaffold(
      appBar: UsersAppBar(
        city: city,
        loading: model.loading,
        onRefresh: () => unawaited(model.load()),
      ), // UsersAppBar
      // A spinner only when there is nothing to show yet; a reload keeps
      // the current list on screen with a thin progress bar instead.
      body: model.loading && model.items.isEmpty
          ? const LoadingView()
          : error != null
          ? UsersErrorView(error: error, onRetry: () => unawaited(model.load()))
          : Column(
              children: [
                if (model.loading) const LinearProgressIndicator(),
                if (model.fromCache)
                  OfflineBanner(
                    onRetry: model.loading
                        ? null
                        : () => unawaited(model.load()),
                  ), // OfflineBanner
                if (city != null)
                  CityFilterRow(
                    city: city,
                    onClear: () => unawaited(settings.setCity(null)),
                  ), // CityFilterRow
                Expanded(
                  child: visible.isEmpty
                      ? EmptyUsersView(city: city)
                      : UserList(users: visible, onRefresh: model.load),
                ), // Expanded
              ],
            ), // Column
    ); // Scaffold
  }
}
