import 'package:flutter/material.dart';

import '../user.dart';
import 'user_tile.dart';
import 'users_empty_view.dart';
import 'users_header.dart';

class UserList extends StatelessWidget {
  const UserList({
    required this.users,
    required this.onRefresh,
    this.fromCache = false,
    this.cityFilter,
    this.onClearCity,
    super.key,
  });

  final List<User> users;
  final Future<void> Function() onRefresh;
  final bool fromCache;
  final String? cityFilter;
  final VoidCallback? onClearCity;

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) {
      return UsersEmptyView(
        onRefresh: onRefresh,
        cityFilter: cityFilter,
        onClearCity: onClearCity,
      );
    }

    return Column(
      children: [
        UsersHeader(count: users.length, fromCache: fromCache),
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: users.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) => UserTile(user: users[index]),
            ),
          ),
        ),
      ],
    );
  }
}
