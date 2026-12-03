import 'package:flutter/material.dart';

class SignOutCard extends StatelessWidget {
  const SignOutCard({required this.onSignOut, super.key});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return Card(
      child: ListTile(
        key: const ValueKey('sign-out-tile'),
        leading: Icon(Icons.logout, color: errorColor),
        title: Text('Sign out', style: TextStyle(color: errorColor)),
        subtitle: const Text('Delete the saved token from secure storage'),
        onTap: onSignOut,
      ),
    );
  }
}
