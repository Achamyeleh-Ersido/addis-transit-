import 'package:flutter/material.dart';

import '../models/operator.dart';

class FilterChipsRow extends StatelessWidget {
  const FilterChipsRow({
    super.key,
    required this.selectedOperators,
    required this.vehicleType,
    required this.onOperatorToggle,
    required this.onVehicleTypeChanged,
    required this.onClear,
  });

  final Set<OperatorId> selectedOperators;
  final OperatorType? vehicleType;
  final ValueChanged<OperatorId> onOperatorToggle;
  final ValueChanged<OperatorType?> onVehicleTypeChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasFilters =
        selectedOperators.isNotEmpty || vehicleType != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Filters', style: theme.textTheme.titleSmall),
            const Spacer(),
            if (hasFilters)
              TextButton(onPressed: onClear, child: const Text('Clear')),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final id in OperatorId.values)
              FilterChip(
                label: Text(id.label),
                selected: selectedOperators.contains(id),
                onSelected: (_) => onOperatorToggle(id),
              ),
            FilterChip(
              label: const Text('Bus'),
              selected: vehicleType == OperatorType.bus,
              onSelected: (selected) => onVehicleTypeChanged(
                selected ? OperatorType.bus : null,
              ),
            ),
            FilterChip(
              label: const Text('Minibus'),
              selected: vehicleType == OperatorType.minibus,
              onSelected: (selected) => onVehicleTypeChanged(
                selected ? OperatorType.minibus : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
