import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../users/users_model.dart';
import 'about_screen.dart';
import 'settings_model.dart';
import 'widgets/about_card.dart';
import 'widgets/city_filter_card.dart';
import 'widgets/sign_out_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  List<String> _availableCities(SettingsModel settings, UsersModel users) {
    final citySet = <String>{
      for (final u in users.items)
        if (u.address.city.isNotEmpty) u.address.city,
    };
    final selected = settings.city;
    if (selected != null) {
      citySet.add(selected);
    }
    return citySet.toList()..sort();
  }

  Future<void> _signOut(BuildContext context) async {
    final navigator = Navigator.of(context);
    await context.read<AuthModel>().logout();
    if (!context.mounted) return;
    navigator.popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final users = context.watch<UsersModel>();
    final cities = _availableCities(settings, users);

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
              onChanged: (value) => unawaited(settings.setDark(value)),
            ),
          ),
          const SizedBox(height: 16),
          CityFilterCard(
            selectedCity: settings.city,
            cities: cities,
            onChanged: (value) => unawaited(settings.setCity(value)),
          ),
          const SizedBox(height: 16),
          AboutCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
          const SizedBox(height: 16),
          SignOutCard(onSignOut: () => unawaited(_signOut(context))),
        ],
      ),
    );
  }
}
