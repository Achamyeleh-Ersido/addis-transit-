import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/route_repository.dart';
import '../models/fare_estimate.dart';
import '../models/operator.dart';
import '../models/operator_model.dart';
import '../models/route_model.dart';
import '../models/stop.dart';

final routeRepositoryProvider = FutureProvider<RouteRepository>((ref) {
  return RouteRepository.loadFromAssets();
});

class SearchFilters {
  const SearchFilters({
    this.query = '',
    this.operators = const {},
    this.vehicleType,
  });

  final String query;
  final Set<OperatorId> operators;
  final OperatorType? vehicleType;

  SearchFilters copyWith({
    String? query,
    Set<OperatorId>? operators,
    OperatorType? vehicleType,
    bool clearVehicleType = false,
  }) {
    return SearchFilters(
      query: query ?? this.query,
      operators: operators ?? this.operators,
      vehicleType: clearVehicleType ? null : (vehicleType ?? this.vehicleType),
    );
  }
}

class SearchFiltersNotifier extends StateNotifier<SearchFilters> {
  SearchFiltersNotifier() : super(const SearchFilters());

  void setQuery(String query) => state = state.copyWith(query: query);

  void toggleOperator(OperatorId id) {
    final next = Set<OperatorId>.from(state.operators);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = state.copyWith(operators: next);
  }

  void setVehicleType(OperatorType? type) {
    if (type == null) {
      state = state.copyWith(clearVehicleType: true);
    } else {
      state = state.copyWith(vehicleType: type);
    }
  }

  void clearAll() => state = const SearchFilters();
}

final searchFiltersProvider =
    StateNotifierProvider<SearchFiltersNotifier, SearchFilters>((ref) {
  return SearchFiltersNotifier();
});

class TripPlannerState {
  const TripPlannerState({this.fromStopId, this.toStopId});

  final String? fromStopId;
  final String? toStopId;

  bool get isComplete => fromStopId != null && toStopId != null;

  TripPlannerState copyWith({String? fromStopId, String? toStopId}) {
    return TripPlannerState(
      fromStopId: fromStopId ?? this.fromStopId,
      toStopId: toStopId ?? this.toStopId,
    );
  }
}

class TripPlannerNotifier extends StateNotifier<TripPlannerState> {
  TripPlannerNotifier() : super(const TripPlannerState());

  void setFrom(String? stopId) => state = TripPlannerState(
        fromStopId: stopId,
        toStopId: state.toStopId,
      );

  void setTo(String? stopId) => state = TripPlannerState(
        fromStopId: state.fromStopId,
        toStopId: stopId,
      );

  void swap() => state = TripPlannerState(
        fromStopId: state.toStopId,
        toStopId: state.fromStopId,
      );

  void clear() => state = const TripPlannerState();
}

final tripPlannerProvider =
    StateNotifierProvider<TripPlannerNotifier, TripPlannerState>((ref) {
  return TripPlannerNotifier();
});

final filteredRoutesProvider = Provider<AsyncValue<List<TransitRoute>>>((ref) {
  final repoAsync = ref.watch(routeRepositoryProvider);
  final filters = ref.watch(searchFiltersProvider);

  return repoAsync.whenData((repo) {
    return repo.filterRoutes(
      query: filters.query,
      operators: filters.operators,
      vehicleType: filters.vehicleType,
    );
  });
});

final fareEstimatesProvider = Provider<AsyncValue<List<FareEstimate>>>((ref) {
  final repoAsync = ref.watch(routeRepositoryProvider);
  final trip = ref.watch(tripPlannerProvider);
  final filters = ref.watch(searchFiltersProvider);

  if (!trip.isComplete) {
    return const AsyncValue.data([]);
  }

  return repoAsync.whenData((repo) {
    return repo.findRoutesBetween(
      fromStopId: trip.fromStopId!,
      toStopId: trip.toStopId!,
      operators: filters.operators,
      vehicleType: filters.vehicleType,
    );
  });
});

final allStopsProvider = Provider<AsyncValue<List<TransitStop>>>((ref) {
  return ref.watch(routeRepositoryProvider).whenData((repo) => repo.stops);
});

final allOperatorsProvider =
    Provider<AsyncValue<List<TransitOperator>>>((ref) {
  return ref
      .watch(routeRepositoryProvider)
      .whenData((repo) => repo.operators);
});
