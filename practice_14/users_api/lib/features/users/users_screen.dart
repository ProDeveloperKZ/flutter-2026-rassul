import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';
import 'user.dart';
import 'users_model.dart';
import 'widgets/city_filter_bar.dart';
import 'widgets/generic_error_view.dart';
import 'widgets/loading_view.dart';
import 'widgets/offline_banner.dart';
import 'widgets/offline_view.dart';
import 'widgets/request_error_view.dart';
import 'widgets/server_error_view.dart';
import 'widgets/user_list.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  void _openRoute(BuildContext context, Widget screen) {
    unawaited(
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen)),
    );
  }

  List<User> _filterByCity(List<User> items, String? selectedCity) {
    if (selectedCity == null) return items;
    return [
      for (final user in items)
        if (user.address.city == selectedCity) user,
    ];
  }

  Widget _stateContent(UsersModel m, SettingsModel settings, String? city) {
    if (m.loading) return const LoadingView();
    return switch (m.error) {
      null => UserList(
        users: _filterByCity(m.items, city),
        fromCache: m.fromCache,
        cityFilter: city,
        onClearCity: () => unawaited(settings.setCity(null)),
        onRefresh: m.load,
      ),
      NoConnectionException() => OfflineView(onRetry: m.load),
      NotFoundException() => const RequestErrorView(
        title: 'Not found',
        message: 'The requested users could not be found (404).',
      ),
      UnauthorizedException() => const RequestErrorView(
        title: 'Unauthorized',
        message: 'You are not authorized to view users (401).',
      ),
      ServerException(:final status) => ServerErrorView(
        status: status,
        onRetry: m.load,
      ),
      BadResponseException() => const GenericErrorView(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    final settings = context.watch<SettingsModel>();
    final city = settings.city;
    final showTopStrips = !m.loading && m.error == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            key: const ValueKey('profile-button'),
            tooltip: 'Profile',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => _openRoute(context, const ProfileScreen()),
          ),
          IconButton(
            key: const ValueKey('settings-button'),
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _openRoute(context, const SettingsScreen()),
          ),
        ],
      ),
      body: Column(
        children: [
          if (showTopStrips && m.fromCache)
            OfflineBanner(onRetry: () => unawaited(m.load())),
          if (showTopStrips && city != null)
            CityFilterBar(
              city: city,
              onClear: () => unawaited(settings.setCity(null)),
            ),
          Expanded(child: _stateContent(m, settings, city)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add-user-fab'),
        onPressed: () => _openRoute(context, const NewUserScreen()),
        icon: const Icon(Icons.person_add),
        label: const Text('New user'),
      ),
    );
  }
}
