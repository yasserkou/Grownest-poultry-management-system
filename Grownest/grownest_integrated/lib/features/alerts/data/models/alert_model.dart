class AlertModel {
  final String? id;
  final String? userId;
  final String  type;
  final String  lot;
  final String? food;
  final double? quantity;
  final int?    number;
  final String  reason;
  final String  date;
  // vaccin
  final String? vaccinName;
  final int?    scheduledDay;

  const AlertModel({
    this.id,
    this.userId,
    required this.type,
    required this.lot,
    this.food,
    this.quantity,
    this.number,
    required this.reason,
    required this.date,
    this.vaccinName,
    this.scheduledDay,
  });

  factory AlertModel.fromMap(Map<String, dynamic> m) => AlertModel(
    id:           m['id']?.toString(),
    userId:       m['userId']?.toString(),
    type:         m['type']?.toString() ?? '',
    lot:          m['lot']?.toString() ?? '',
    food:         m['food']?.toString(),
    quantity:     (m['quantity'] as num?)?.toDouble(),
    number:       (m['number'] as num?)?.toInt(),
    reason:       m['reason']?.toString() ?? '',
    date:         m['date']?.toString() ?? '',
    vaccinName:   m['vaccinName']?.toString(),
    scheduledDay: (m['scheduledDay'] as num?)?.toInt(),
  );

  Map<String, dynamic> toMap() => {
    'id':           id,
    'userId':       userId,
    'type':         type,
    'lot':          lot,
    'food':         food,
    'quantity':     quantity,
    'number':       number,
    'reason':       reason,
    'date':         date,
    'vaccinName':   vaccinName,
    'scheduledDay': scheduledDay,
  };
}
