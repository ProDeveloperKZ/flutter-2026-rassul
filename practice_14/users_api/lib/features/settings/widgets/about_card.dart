import 'package:flutter/material.dart';

class AboutCard extends StatelessWidget {
  const AboutCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        key: const ValueKey('about-tile'),
        leading: const Icon(Icons.info_outline),
        title: const Text('About'),
        subtitle: const Text('Version, build mode, environment, and licences'),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
