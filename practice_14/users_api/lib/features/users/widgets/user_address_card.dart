import 'package:flutter/material.dart';

import '../user.dart';

class UserAddressCard extends StatelessWidget {
  const UserAddressCard({required this.address, super.key});

  final Address address;

  @override
  Widget build(BuildContext context) {
    final line1 = [
      address.street,
      address.suite,
    ].where((part) => part.isNotEmpty).join(', ');
    final line2 = [
      address.city,
      address.zipcode,
    ].where((part) => part.isNotEmpty).join(', ');

    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text(line1.isEmpty ? 'Street not provided' : line1),
            subtitle: Text(line2),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.public_outlined),
            title: const Text('Coordinates'),
            subtitle: Text('lat ${address.geo.lat}, lng ${address.geo.lng}'),
          ),
        ],
      ),
    );
  }
}
