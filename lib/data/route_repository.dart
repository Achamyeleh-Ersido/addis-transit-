import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/fare_estimate.dart';
import '../models/operator.dart';
import '../models/operator_model.dart';
import '../models/route_model.dart';
import '../models/stop.dart';

class RouteRepository {
  RouteRepository({
    List<TransitStop>? stops,
    List<TransitOperator>? operators,
    List<TransitRoute>? routes,
    this.datasetNote,
  })  : _stops = stops ?? [],
        _operators = operators ?? [],
        _routes = routes ?? [];

  final List<TransitStop> _stops;
  final List<TransitOperator> _operators;
  final List<TransitRoute> _routes;
  final String? datasetNote;

  List<TransitStop> get stops => List.unmodifiable(_stops);
  List<TransitOperator> get operators => List.unmodifiable(_operators);
  List<TransitRoute> get routes => List.unmodifiable(_routes);

  static Future<RouteRepository> loadFromAssets() async {
    final raw = await rootBundle.loadString('assets/data/routes.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;

    final stops = (json['stops'] as List<dynamic>)
        .map((e) => TransitStop.fromJson(e as Map<String, dynamic>))
        .toList();

    final operators = (json['operators'] as List<dynamic>)
        .map((e) => TransitOperator.fromJson(e as Map<String, dynamic>))
        .toList();

    final routes = (json['routes'] as List<dynamic>)
        .map((e) => TransitRoute.fromJson(e as Map<String, dynamic>))
        .toList();

    final note = (json['meta'] as Map<String, dynamic>?)?['note'] as String?;

    return RouteRepository(
      stops: stops,
      operators: operators,
      routes: routes,
      datasetNote: note,
    );
  }

  TransitStop? stopById(String id) {
    for (final stop in _stops) {
      if (stop.id == id) return stop;
    }
    return null;
  }

  TransitOperator? operatorById(OperatorId id) {
    for (final operator in _operators) {
      if (operator.id == id) return operator;
    }
    return null;
  }

  List<TransitStop> searchStops(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return stops;

    return stops.where((stop) {
      return stop.name.toLowerCase().contains(q) ||
          stop.area.toLowerCase().contains(q);
    }).toList();
  }

  List<TransitRoute> filterRoutes({
    String query = '',
    Set<OperatorId> operators = const {},
    OperatorType? vehicleType,
  }) {
    final q = query.trim().toLowerCase();

    return routes.where((route) {
      if (operators.isNotEmpty && !operators.contains(route.operatorId)) {
        return false;
      }

      if (vehicleType != null) {
        final op = operatorById(route.operatorId);
        if (op == null || op.type != vehicleType) return false;
      }

      if (q.isEmpty) return true;

      final op = operatorById(route.operatorId);
      final haystack = [
        route.name,
        route.number,
        op?.name ?? '',
        ...(route.notes != null ? [route.notes!] : []),
        ...route.stopIds.map((id) => stopById(id)?.name ?? ''),
      ].join(' ').toLowerCase();

      return haystack.contains(q);
    }).toList();
  }

  List<FareEstimate> findRoutesBetween({
    required String fromStopId,
    required String toStopId,
    Set<OperatorId> operators = const {},
    OperatorType? vehicleType,
  }) {
    final fromStop = stopById(fromStopId);
    final toStop = stopById(toStopId);
    if (fromStop == null || toStop == null || fromStopId == toStopId) {
      return [];
    }

    final estimates = <FareEstimate>[];

    for (final route in routes) {
      if (!route.connects(fromStopId, toStopId)) continue;

      if (operators.isNotEmpty && !operators.contains(route.operatorId)) {
        continue;
      }

      final operator = operatorById(route.operatorId);
      if (operator == null) continue;

      if (vehicleType != null && operator.type != vehicleType) continue;

      final distance = route.segmentDistanceKm(fromStopId, toStopId);
      final fare = operator.estimateFare(distance);

      final totalStops = route.stopIds.length - 1;
      final fromIndex = route.stopIds.indexOf(fromStopId);
      final toIndex = route.stopIds.indexOf(toStopId);
      final segmentStops = (fromIndex - toIndex).abs();
      final minutes = totalStops <= 0
          ? route.estimatedMinutes
          : ((route.estimatedMinutes * segmentStops / totalStops).round())
              .clamp(5, route.estimatedMinutes);

      estimates.add(
        FareEstimate(
          route: route,
          operator: operator,
          fromStop: fromStop,
          toStop: toStop,
          distanceKm: distance,
          fareEtb: fare,
          estimatedMinutes: minutes,
        ),
      );
    }

    estimates.sort((a, b) => a.fareEtb.compareTo(b.fareEtb));
    return estimates;
  }
}
