class AlertEntity {
  final String  id;
  final String? userId;
  final String  type; // "alimentation" | "mortality" | "vaccin"
  final String  lot;
  final String  reason;
  final String  date;
  // alimentation
  final String? food;
  final double? quantity;
  // mortality
  final int?    number;
  // vaccin
  final String? vaccinName;
  final int?    scheduledDay;

  const AlertEntity({
    required this.id,
    this.userId,
    required this.type,
    required this.lot,
    required this.reason,
    required this.date,
    this.food,
    this.quantity,
    this.number,
    this.vaccinName,
    this.scheduledDay,
  });

  bool get isMortality    => type == 'mortality';
  bool get isAlimentation => type == 'alimentation';
  bool get isVaccin       => type == 'vaccin';
}
