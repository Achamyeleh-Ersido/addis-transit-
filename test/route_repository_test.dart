import 'package:addis_transit_helper/data/route_repository.dart';
import 'package:addis_transit_helper/models/operator.dart';
import 'package:addis_transit_helper/models/operator_model.dart';
import 'package:addis_transit_helper/models/route_model.dart';
import 'package:addis_transit_helper/models/stop.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late RouteRepository repo;

  setUp(() {
    repo = RouteRepository(
      stops: const [
        TransitStop(id: 'piassa', name: 'Piassa', area: 'Arada'),
        TransitStop(id: 'meskel', name: 'Meskel Square', area: 'Kirkos'),
        TransitStop(id: 'bole', name: 'Bole', area: 'Bole'),
      ],
      operators: const [
        TransitOperator(
          id: OperatorId.anbessa,
          name: 'Anbessa',
          type: OperatorType.bus,
          description: 'City bus',
          baseFare: 10,
          farePerKm: 2.5,
          colorHex: '#006B3F',
        ),
        TransitOperator(
          id: OperatorId.higer,
          name: 'Higer',
          type: OperatorType.minibus,
          description: 'Minibus',
          baseFare: 15,
          farePerKm: 4,
          colorHex: '#1565C0',
        ),
      ],
      routes: const [
        TransitRoute(
          id: 'anb-01',
          operatorId: OperatorId.anbessa,
          number: '01',
          name: 'Piassa to Bole',
          stopIds: ['piassa', 'meskel', 'bole'],
          distanceKm: 8,
          estimatedMinutes: 40,
          frequency: 'Every 10 min',
        ),
        TransitRoute(
          id: 'hig-45',
          operatorId: OperatorId.higer,
          number: '45',
          name: 'Piassa to Bole Minibus',
          stopIds: ['piassa', 'meskel', 'bole'],
          distanceKm: 8,
          estimatedMinutes: 35,
          frequency: 'Very frequent',
        ),
      ],
    );
  });

  test('findRoutesBetween returns fare estimates sorted by price', () {
    final estimates = repo.findRoutesBetween(
      fromStopId: 'piassa',
      toStopId: 'bole',
    );

    expect(estimates, hasLength(2));
    expect(estimates.first.fromStop.name, 'Piassa');
    expect(estimates.first.toStop.name, 'Bole');
    expect(estimates.first.fareEtb, greaterThan(0));

    for (var i = 1; i < estimates.length; i++) {
      expect(
        estimates[i].fareEtb,
        greaterThanOrEqualTo(estimates[i - 1].fareEtb),
      );
    }
  });

  test('filterRoutes respects operator filter', () {
    final filtered = repo.filterRoutes(operators: {OperatorId.higer});

    expect(filtered, hasLength(1));
    expect(filtered.single.operatorId, OperatorId.higer);
  });

  test('filterRoutes matches stop names in search query', () {
    final filtered = repo.filterRoutes(query: 'meskel');

    expect(filtered, hasLength(2));
  });
}
