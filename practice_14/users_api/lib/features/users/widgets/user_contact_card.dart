import 'package:flutter/material.dart';

class UserContactCard extends StatelessWidget {
  const UserContactCard({
    required this.email,
    required this.phone,
    required this.phoneDigits,
    required this.website,
    required this.onEmailTap,
    required this.onPhoneTap,
    required this.onWebsiteTap,
    super.key,
  });

  final String email;
  final String phone;
  final String phoneDigits;
  final String? website;
  final VoidCallback onEmailTap;
  final VoidCallback? onPhoneTap;
  final VoidCallback? onWebsiteTap;

  @override
  Widget build(BuildContext context) {
    final phoneSubtitle = phone.isEmpty
        ? 'Not provided'
        : '$phone\nNormalized: $phoneDigits';
    return Card(
      child: Column(
        children: [
          ListTile(
            key: const ValueKey('detail-email-tile'),
            leading: const Icon(Icons.email_outlined),
            title: const Text('Email'),
            subtitle: Text(email),
            trailing: const Icon(Icons.open_in_new),
            onTap: onEmailTap,
          ),
          const Divider(height: 1),
          ListTile(
            key: const ValueKey('detail-phone-tile'),
            leading: const Icon(Icons.phone_outlined),
            title: const Text('Phone'),
            subtitle: Text(phoneSubtitle),
            isThreeLine: phone.isNotEmpty,
            trailing: onPhoneTap != null ? const Icon(Icons.open_in_new) : null,
            onTap: onPhoneTap,
          ),
          const Divider(height: 1),
          ListTile(
            key: const ValueKey('detail-website-tile'),
            leading: const Icon(Icons.language_outlined),
            title: const Text('Website'),
            subtitle: Text(website ?? 'Not provided'),
            trailing: onWebsiteTap != null
                ? const Icon(Icons.open_in_new)
                : null,
            onTap: onWebsiteTap,
          ),
        ],
      ),
    );
  }
}
