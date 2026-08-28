/// Transit operator types serving Addis Ababa.
enum OperatorType { bus, minibus }

/// Supported operators in the dataset.
enum OperatorId { anbessa, sheger, higer }

extension OperatorIdX on OperatorId {
  String get label => switch (this) {
        OperatorId.anbessa => 'Anbessa',
        OperatorId.sheger => 'Sheger',
        OperatorId.higer => 'Higer',
      };

  static OperatorId? tryParse(String value) {
    return switch (value.toLowerCase()) {
      'anbessa' => OperatorId.anbessa,
      'sheger' => OperatorId.sheger,
      'higer' => OperatorId.higer,
      _ => null,
    };
  }
}
