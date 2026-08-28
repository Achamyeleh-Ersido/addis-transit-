import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/route_repository.dart';
import '../models/operator.dart';
import '../models/route_model.dart';
import '../providers/route_providers.dart';
import '../widgets/filter_chips.dart';
import '../widgets/route_card.dart';
import 'plan_trip_screen.dart';
import 'route_detail_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tabIndex = 0;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openRouteDetail(TransitRoute route, RouteRepository repo) {
    final operator = repo.operatorById(route.operatorId);
    if (operator == null) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RouteDetailScreen(route: route, operator: operator),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repoAsync = ref.watch(routeRepositoryProvider);
    final filters = ref.watch(searchFiltersProvider);
    final routesAsync = ref.watch(filteredRoutesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Addis Transit Helper'),
            Text(
              'Bus & minibus routes · fare estimates',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        toolbarHeight: 72,
      ),
      body: repoAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Failed to load routes: $e')),
        data: (repo) => IndexedStack(
          index: _tabIndex,
          children: [
            _RoutesTab(
              searchController: _searchController,
              filters: filters,
              routesAsync: routesAsync,
              onSearchChanged: (q) =>
                  ref.read(searchFiltersProvider.notifier).setQuery(q),
              onOperatorToggle: (id) =>
                  ref.read(searchFiltersProvider.notifier).toggleOperator(id),
              onVehicleTypeChanged: (type) => ref
                  .read(searchFiltersProvider.notifier)
                  .setVehicleType(type),
              onClearFilters: () =>
                  ref.read(searchFiltersProvider.notifier).clearAll(),
              onRouteTap: (route) => _openRouteDetail(route, repo),
              datasetNote: repo.datasetNote,
            ),
            const PlanTripScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.directions_bus_outlined),
            selectedIcon: Icon(Icons.directions_bus),
            label: 'Routes',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route),
            label: 'Plan Trip',
          ),
        ],
      ),
    );
  }
}

class _RoutesTab extends StatelessWidget {
  const _RoutesTab({
    required this.searchController,
    required this.filters,
    required this.routesAsync,
    required this.onSearchChanged,
    required this.onOperatorToggle,
    required this.onVehicleTypeChanged,
    required this.onClearFilters,
    required this.onRouteTap,
    this.datasetNote,
  });

  final TextEditingController searchController;
  final SearchFilters filters;
  final AsyncValue<List<TransitRoute>> routesAsync;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<OperatorId> onOperatorToggle;
  final ValueChanged<OperatorType?> onVehicleTypeChanged;
  final VoidCallback onClearFilters;
  final void Function(TransitRoute route) onRouteTap;
  final String? datasetNote;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SearchBar(
                  controller: searchController,
                  hintText: 'Search routes, stops, areas…',
                  leading: const Icon(Icons.search),
                  onChanged: onSearchChanged,
                  trailing: [
                    if (searchController.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          searchController.clear();
                          onSearchChanged('');
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                FilterChipsRow(
                  selectedOperators: filters.operators,
                  vehicleType: filters.vehicleType,
                  onOperatorToggle: onOperatorToggle,
                  onVehicleTypeChanged: onVehicleTypeChanged,
                  onClear: onClearFilters,
                ),
                if (datasetNote != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    datasetNote!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        routesAsync.when(
          loading: () => const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => SliverFillRemaining(
            child: Center(child: Text('Error: $e')),
          ),
          data: (routes) {
            if (routes.isEmpty) {
              return const SliverFillRemaining(
                child: Center(
                  child: Text('No routes match your search.'),
                ),
              );
            }

            return SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final route = routes[index];
                  return Consumer(
                    builder: (context, ref, _) {
                      final repo = ref.watch(routeRepositoryProvider).value!;
                      final operator = repo.operatorById(route.operatorId)!;
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        child: RouteCard(
                          route: route,
                          operator: operator,
                          onTap: () => onRouteTap(route),
                        ),
                      );
                    },
                  );
                },
                childCount: routes.length,
              ),
            );
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}
