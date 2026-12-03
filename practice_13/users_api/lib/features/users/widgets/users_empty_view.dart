import 'package:flutter/material.dart';

class UsersEmptyView extends StatelessWidget {
  const UsersEmptyView({
    required this.onRefresh,
    this.cityFilter,
    this.onClearCity,
    super.key,
  });

  final Future<void> Function() onRefresh;
  final String? cityFilter;
  final VoidCallback? onClearCity;

  @override
  Widget build(BuildContext context) {
    final city = cityFilter;
    final clear = onClearCity;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 48),
          const Icon(Icons.location_city_outlined, size: 56),
          const SizedBox(height: 16),
          Text(
            city == null ? 'No users yet' : 'No users in $city',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (city != null && clear != null) ...[
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: clear,
                child: const Text('Clear city filter'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
