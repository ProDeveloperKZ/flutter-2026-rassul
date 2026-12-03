import 'package:flutter/material.dart';

class CityFilterCard extends StatelessWidget {
  const CityFilterCard({
    required this.selectedCity,
    required this.cities,
    required this.onChanged,
    super.key,
  });

  final String? selectedCity;
  final List<String> cities;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: DropdownButtonFormField<String?>(
          key: const ValueKey('city-filter-dropdown'),
          initialValue: selectedCity,
          decoration: const InputDecoration(
            labelText: 'City filter',
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('All cities'),
            ),
            for (final city in cities)
              DropdownMenuItem<String?>(value: city, child: Text(city)),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
