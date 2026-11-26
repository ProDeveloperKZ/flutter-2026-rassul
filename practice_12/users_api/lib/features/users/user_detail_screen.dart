import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../auth/auth_model.dart';
import 'user.dart';

typedef UrlLauncher = Future<bool> Function(Uri uri);

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({required this.user, this.urlLauncher, super.key});

  final User user;
  final UrlLauncher? urlLauncher;

  Future<void> _openUri(BuildContext context, Uri uri) async {
    final launch = urlLauncher ?? launchUrl;
    var launched = false;
    try {
      launched = await launch(uri);
    } on PlatformException {
      launched = false;
    }
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('No app can open this')));
    }
  }

  Uri? _websiteUri(String? rawWebsite) {
    final trimmed = rawWebsite?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Uri.parse(trimmed);
    }
    return Uri.parse('https://$trimmed');
  }

  Future<void> _copyDebugToken(BuildContext context) async {
    final token = await context.read<AuthModel>().readDebugToken();
    if (!context.mounted) return;
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('No token saved')));
      return;
    }
    await Clipboard.setData(ClipboardData(text: token));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Token copied to clipboard')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final website = user.website;
    final websiteUri = _websiteUri(website);
    final phoneDigits = user.phoneDigits;

    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(radius: 28, child: Text('${user.id}')),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: theme.textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          '@${user.username}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Contact', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  key: const ValueKey('detail-email-tile'),
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Email'),
                  subtitle: Text(user.email),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () {
                    unawaited(
                      _openUri(
                        context,
                        Uri(scheme: 'mailto', path: user.email),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  key: const ValueKey('detail-phone-tile'),
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text('Phone'),
                  subtitle: Text(
                    user.phone.isEmpty
                        ? 'Not provided'
                        : '${user.phone}\nNormalized: $phoneDigits',
                  ),
                  isThreeLine: user.phone.isNotEmpty,
                  trailing: phoneDigits.isNotEmpty
                      ? const Icon(Icons.open_in_new)
                      : null,
                  onTap: phoneDigits.isNotEmpty
                      ? () {
                          unawaited(
                            _openUri(
                              context,
                              Uri(scheme: 'tel', path: phoneDigits),
                            ),
                          );
                        }
                      : null,
                ),
                const Divider(height: 1),
                ListTile(
                  key: const ValueKey('detail-website-tile'),
                  leading: const Icon(Icons.language_outlined),
                  title: const Text('Website'),
                  subtitle: Text(website ?? 'Not provided'),
                  trailing: websiteUri != null
                      ? const Icon(Icons.open_in_new)
                      : null,
                  onTap: websiteUri != null
                      ? () {
                          unawaited(_openUri(context, websiteUri));
                        }
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Address', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(
                    [
                          user.address.street,
                          user.address.suite,
                        ].where((part) => part.isNotEmpty).join(', ').isEmpty
                        ? 'Street not provided'
                        : [
                            user.address.street,
                            user.address.suite,
                          ].where((part) => part.isNotEmpty).join(', '),
                  ),
                  subtitle: Text(
                    [
                      user.address.city,
                      user.address.zipcode,
                    ].where((part) => part.isNotEmpty).join(', '),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.public_outlined),
                  title: const Text('Coordinates'),
                  subtitle: Text(
                    'lat ${user.address.geo.lat}, lng ${user.address.geo.lng}',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Company', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.business_outlined),
              title: Text(
                user.company.name.isEmpty ? 'Not provided' : user.company.name,
              ),
              subtitle: user.company.catchPhrase.isEmpty
                  ? null
                  : Text(user.company.catchPhrase),
            ),
          ),
          if (kDebugMode) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              key: const ValueKey('copy-token-button'),
              onPressed: () {
                unawaited(_copyDebugToken(context));
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copy token to clipboard'),
            ),
          ],
        ],
      ),
    );
  }
}
