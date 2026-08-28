import 'operator.dart';

class TransitOperator {
  const TransitOperator({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.baseFare,
    required this.farePerKm,
    required this.colorHex,
  });

  final OperatorId id;
  final String name;
  final OperatorType type;
  final String description;
  final double baseFare;
  final double farePerKm;
  final String colorHex;

  factory TransitOperator.fromJson(Map<String, dynamic> json) {
    final id = OperatorIdX.tryParse(json['id'] as String);
    if (id == null) {
      throw FormatException('Unknown operator: ${json['id']}');
    }

    final typeRaw = json['type'] as String;
    final type = typeRaw == 'minibus' ? OperatorType.minibus : OperatorType.bus;

    return TransitOperator(
      id: id,
      name: json['name'] as String,
      type: type,
      description: json['description'] as String,
      baseFare: (json['baseFare'] as num).toDouble(),
      farePerKm: (json['farePerKm'] as num).toDouble(),
      colorHex: json['color'] as String,
    );
  }

  double estimateFare(double distanceKm) {
    return baseFare + (distanceKm * farePerKm);
  }
}
