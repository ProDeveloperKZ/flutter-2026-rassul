import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final users = context.watch<UsersModel>().items;

    final citySet = <String>{
      for (final u in users)
        if (u.address.city.isNotEmpty) u.address.city,
    };
    final selectedCity = settings.city;
    if (selectedCity != null) {
      citySet.add(selectedCity);
    }
    final cities = citySet.toList()..sort();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: SwitchListTile(
              key: const ValueKey('dark-mode-switch'),
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark mode'),
              subtitle: const Text('Saved in shared preferences'),
              value: settings.dark,
              onChanged: (value) {
                unawaited(settings.setDark(value));
              },
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: DropdownButtonFormField<String?>(
                key: const ValueKey('city-filter-dropdown'),
                initialValue: selectedCity,
                decoration: const InputDecoration(
                  labelText: 'City filter',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('All cities'),
                  ),
                  for (final city in cities)
                    DropdownMenuItem<String?>(value: city, child: Text(city)),
                ],
                onChanged: (value) {
                  unawaited(settings.setCity(value));
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              key: const ValueKey('sign-out-tile'),
              leading: Icon(
                Icons.logout,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(
                'Sign out',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              subtitle: const Text(
                'Delete the saved token from secure storage',
              ),
              onTap: () async {
                final navigator = Navigator.of(context);
                await context.read<AuthModel>().logout();
                if (!context.mounted) return;
                navigator.popUntil((route) => route.isFirst);
              },
            ),
          ),
        ],
      ),
    );
  }
}
