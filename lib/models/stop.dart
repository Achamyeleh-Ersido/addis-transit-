class TransitStop {
  const TransitStop({
    required this.id,
    required this.name,
    required this.area,
  });

  final String id;
  final String name;
  final String area;

  factory TransitStop.fromJson(Map<String, dynamic> json) {
    return TransitStop(
      id: json['id'] as String,
      name: json['name'] as String,
      area: json['area'] as String,
    );
  }

  String get displayLabel => '$name ($area)';
}
