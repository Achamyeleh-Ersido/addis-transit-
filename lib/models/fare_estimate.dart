import 'operator_model.dart';
import 'route_model.dart';
import 'stop.dart';

class FareEstimate {
  const FareEstimate({
    required this.route,
    required this.operator,
    required this.fromStop,
    required this.toStop,
    required this.distanceKm,
    required this.fareEtb,
    required this.estimatedMinutes,
  });

  final TransitRoute route;
  final TransitOperator operator;
  final TransitStop fromStop;
  final TransitStop toStop;
  final double distanceKm;
  final double fareEtb;
  final int estimatedMinutes;

  String get formattedFare => '${fareEtb.toStringAsFixed(0)} ETB';

  String get routeLabel => '${operator.name} ${route.number}';
}
