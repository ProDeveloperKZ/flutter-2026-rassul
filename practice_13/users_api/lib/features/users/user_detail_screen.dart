import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../auth/auth_model.dart';
import 'user.dart';
import 'widgets/user_address_card.dart';
import 'widgets/user_company_card.dart';
import 'widgets/user_contact_card.dart';
import 'widgets/user_detail_header.dart';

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
    final websiteUri = _websiteUri(user.website);
    final phoneDigits = user.phoneDigits;

    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          UserDetailHeader(
            id: user.id,
            name: user.name,
            username: user.username,
          ),
          const SizedBox(height: 16),
          Text('Contact', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          UserContactCard(
            email: user.email,
            phone: user.phone,
            phoneDigits: phoneDigits,
            website: user.website,
            onEmailTap: () => unawaited(
              _openUri(context, Uri(scheme: 'mailto', path: user.email)),
            ),
            onPhoneTap: phoneDigits.isNotEmpty
                ? () => unawaited(
                    _openUri(context, Uri(scheme: 'tel', path: phoneDigits)),
                  )
                : null,
            onWebsiteTap: websiteUri != null
                ? () => unawaited(_openUri(context, websiteUri))
                : null,
          ),
          const SizedBox(height: 16),
          Text('Address', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          UserAddressCard(address: user.address),
          const SizedBox(height: 16),
          Text('Company', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          UserCompanyCard(company: user.company),
          if (kDebugMode) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              key: const ValueKey('copy-token-button'),
              onPressed: () => unawaited(_copyDebugToken(context)),
              icon: const Icon(Icons.copy),
              label: const Text('Copy token to clipboard'),
            ),
          ],
        ],
      ),
    );
  }
}
