import 'package:flutter/material.dart';

class UsersHeader extends StatelessWidget {
  const UsersHeader({required this.count, this.fromCache = false, super.key});

  final int count;
  final bool fromCache;

  @override
  Widget build(BuildContext context) {
    final label = count == 1 ? '1 user' : '$count users';
    final source = fromCache ? 'cached' : 'live';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          Text(
            source,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
