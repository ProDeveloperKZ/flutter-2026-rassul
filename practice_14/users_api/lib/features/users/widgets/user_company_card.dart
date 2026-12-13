import 'package:flutter/material.dart';

import '../user.dart';

class UserCompanyCard extends StatelessWidget {
  const UserCompanyCard({required this.company, super.key});

  final Company company;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.business_outlined),
        title: Text(company.name.isEmpty ? 'Not provided' : company.name),
        subtitle: company.catchPhrase.isEmpty
            ? null
            : Text(company.catchPhrase),
      ),
    );
  }
}
