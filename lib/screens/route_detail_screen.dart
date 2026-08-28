import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/operator_model.dart';
import '../models/route_model.dart';
import '../providers/route_providers.dart';
import '../widgets/route_card.dart';

class RouteDetailScreen extends ConsumerWidget {
  const RouteDetailScreen({
    super.key,
    required this.route,
    required this.operator,
    this.highlightFromId,
    this.highlightToId,
  });

  final TransitRoute route;
  final TransitOperator operator;
  final String? highlightFromId;
  final String? highlightToId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(routeRepositoryProvider).value;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Route ${route.number}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RouteCard(
            route: route,
            operator: operator,
          ),
          const SizedBox(height: 20),
          if (highlightFromId != null &&
              highlightToId != null &&
              repo != null) ...[
            _SegmentFareBanner(
              route: route,
              operator: operator,
              fromStopId: highlightFromId!,
              toStopId: highlightToId!,
            ),
            const SizedBox(height: 20),
          ],
          Text('Stops', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < route.stopIds.length; i++)
                  _StopRow(
                    index: i,
                    stopId: route.stopIds[i],
                    stopName: repo?.stopById(route.stopIds[i])?.name ??
                        route.stopIds[i],
                    isFirst: i == 0,
                    isLast: i == route.stopIds.length - 1,
                    isHighlighted: route.stopIds[i] == highlightFromId ||
                        route.stopIds[i] == highlightToId,
                    highlightLabel: route.stopIds[i] == highlightFromId
                        ? 'From'
                        : route.stopIds[i] == highlightToId
                            ? 'To'
                            : null,
                  ),
              ],
            ),
          ),
          if (route.notes != null) ...[
            const SizedBox(height: 20),
            Text('Notes', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              route.notes!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            operator.description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentFareBanner extends StatelessWidget {
  const _SegmentFareBanner({
    required this.route,
    required this.operator,
    required this.fromStopId,
    required this.toStopId,
  });

  final TransitRoute route;
  final TransitOperator operator;
  final String fromStopId;
  final String toStopId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final distance = route.segmentDistanceKm(fromStopId, toStopId);
    final fare = operator.estimateFare(distance);

    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.payments_outlined, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Estimated fare for your trip',
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    '${distance.toStringAsFixed(1)} km segment',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Text(
              '${fare.toStringAsFixed(0)} ETB',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  const _StopRow({
    required this.index,
    required this.stopId,
    required this.stopName,
    required this.isFirst,
    required this.isLast,
    required this.isHighlighted,
    this.highlightLabel,
  });

  final int index;
  final String stopId;
  final String stopName;
  final bool isFirst;
  final bool isLast;
  final bool isHighlighted;
  final String? highlightLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      leading: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (!isFirst)
            Container(width: 2, height: 8, color: theme.dividerColor),
          CircleAvatar(
            radius: 10,
            backgroundColor: isHighlighted
                ? theme.colorScheme.primary
                : theme.colorScheme.surfaceContainerHighest,
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontSize: 10,
                color: isHighlighted
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (!isLast)
            Container(width: 2, height: 8, color: theme.dividerColor),
        ],
      ),
      title: Text(stopName),
      trailing: highlightLabel != null
          ? Chip(
              label: Text(highlightLabel!),
              visualDensity: VisualDensity.compact,
            )
          : null,
    );
  }
}
