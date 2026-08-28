import 'operator.dart';

class TransitRoute {
  const TransitRoute({
    required this.id,
    required this.operatorId,
    required this.number,
    required this.name,
    required this.stopIds,
    required this.distanceKm,
    required this.estimatedMinutes,
    required this.frequency,
    this.notes,
  });

  final String id;
  final OperatorId operatorId;
  final String number;
  final String name;
  final List<String> stopIds;
  final double distanceKm;
  final int estimatedMinutes;
  final String frequency;
  final String? notes;

  factory TransitRoute.fromJson(Map<String, dynamic> json) {
    final operatorId = OperatorIdX.tryParse(json['operatorId'] as String);
    if (operatorId == null) {
      throw FormatException('Unknown operator on route ${json['id']}');
    }

    return TransitRoute(
      id: json['id'] as String,
      operatorId: operatorId,
      number: json['number'] as String,
      name: json['name'] as String,
      stopIds: (json['stops'] as List<dynamic>).cast<String>(),
      distanceKm: (json['distanceKm'] as num).toDouble(),
      estimatedMinutes: json['estimatedMinutes'] as int,
      frequency: json['frequency'] as String,
      notes: json['notes'] as String?,
    );
  }

  bool servesStop(String stopId) => stopIds.contains(stopId);

  bool connects(String fromStopId, String toStopId) {
    final fromIndex = stopIds.indexOf(fromStopId);
    final toIndex = stopIds.indexOf(toStopId);
    return fromIndex != -1 && toIndex != -1 && fromIndex != toIndex;
  }

  /// Returns segment distance proportional to stop count between endpoints.
  double segmentDistanceKm(String fromStopId, String toStopId) {
    final fromIndex = stopIds.indexOf(fromStopId);
    final toIndex = stopIds.indexOf(toStopId);
    if (fromIndex == -1 || toIndex == -1 || fromIndex == toIndex) {
      return 0;
    }

    final start = fromIndex < toIndex ? fromIndex : toIndex;
    final end = fromIndex < toIndex ? toIndex : fromIndex;
    final segmentStops = end - start;
    final totalStops = stopIds.length - 1;
    if (totalStops <= 0) return distanceKm;

    return distanceKm * (segmentStops / totalStops);
  }
}
