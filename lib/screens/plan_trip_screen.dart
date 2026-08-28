import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/stop.dart';
import '../providers/route_providers.dart';
import '../widgets/filter_chips.dart';
import '../widgets/route_card.dart';
import 'route_detail_screen.dart';

class PlanTripScreen extends ConsumerWidget {
  const PlanTripScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trip = ref.watch(tripPlannerProvider);
    final filters = ref.watch(searchFiltersProvider);
    final stopsAsync = ref.watch(allStopsProvider);
    final estimatesAsync = ref.watch(fareEstimatesProvider);
    final repoAsync = ref.watch(routeRepositoryProvider);

    return stopsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Failed to load stops: $e')),
      data: (stops) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Plan your trip',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'Pick where you\'re leaving from and where you\'re going — see routes and estimated fares.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 20),
          _StopSelector(
            label: 'From',
            icon: Icons.trip_origin,
            stops: stops,
            selectedId: trip.fromStopId,
            onChanged: (id) =>
                ref.read(tripPlannerProvider.notifier).setFrom(id),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton.filledTonal(
              onPressed: trip.fromStopId != null || trip.toStopId != null
                  ? () => ref.read(tripPlannerProvider.notifier).swap()
                  : null,
              icon: const Icon(Icons.swap_vert),
              tooltip: 'Swap from / to',
            ),
          ),
          const SizedBox(height: 4),
          _StopSelector(
            label: 'To',
            icon: Icons.place,
            stops: stops,
            selectedId: trip.toStopId,
            onChanged: (id) => ref.read(tripPlannerProvider.notifier).setTo(id),
          ),
          const SizedBox(height: 20),
          FilterChipsRow(
            selectedOperators: filters.operators,
            vehicleType: filters.vehicleType,
            onOperatorToggle: (id) =>
                ref.read(searchFiltersProvider.notifier).toggleOperator(id),
            onVehicleTypeChanged: (type) =>
                ref.read(searchFiltersProvider.notifier).setVehicleType(type),
            onClear: () => ref.read(searchFiltersProvider.notifier).clearAll(),
          ),
          const SizedBox(height: 24),
          if (!trip.isComplete)
            const _EmptyTripHint()
          else
            estimatesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
              data: (estimates) {
                if (estimates.isEmpty) {
                  return const _NoRoutesFound();
                }

                final fromName = stops
                    .firstWhere((s) => s.id == trip.fromStopId)
                    .name;
                final toName =
                    stops.firstWhere((s) => s.id == trip.toStopId).name;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$fromName → $toName',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${estimates.length} option${estimates.length == 1 ? '' : 's'} · sorted by fare',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 12),
                    for (final estimate in estimates)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: FareEstimateCard(
                          estimate: estimate,
                          onTap: () {
                            final repo = repoAsync.value;
                            if (repo == null) return;
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => RouteDetailScreen(
                                  route: estimate.route,
                                  operator: estimate.operator,
                                  highlightFromId: trip.fromStopId,
                                  highlightToId: trip.toStopId,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _StopSelector extends StatelessWidget {
  const _StopSelector({
    required this.label,
    required this.icon,
    required this.stops,
    required this.selectedId,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final List<TransitStop> stops;
  final String? selectedId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: selectedId,
          hint: Text('Select $label'),
          items: [
            for (final stop in stops)
              DropdownMenuItem(
                value: stop.id,
                child: Text(stop.displayLabel),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _EmptyTripHint extends StatelessWidget {
  const _EmptyTripHint();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                'Select both stops to see Anbessa, Sheger, and Higer options with estimated fares.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoRoutesFound extends StatelessWidget {
  const _NoRoutesFound();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'No direct routes found between these stops. Try adjusting filters or pick nearby stops.',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onErrorContainer,
          ),
        ),
      ),
    );
  }
}
