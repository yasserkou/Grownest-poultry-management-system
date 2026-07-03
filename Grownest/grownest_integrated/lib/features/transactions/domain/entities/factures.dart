class FactureRecord {
  final String date;
  final double montant;
  const FactureRecord({required this.date, required this.montant});
  Map<String, dynamic> toMap() => {'date': date, 'montant': montant};
  factory FactureRecord.fromMap(Map<String, dynamic> m) => FactureRecord(
        date:    m['date']?.toString() ?? '',
        montant: (m['montant'] as num?)?.toDouble() ?? 0,
      );
}

class FactureEntity {
  final String                    type;
  final List<FactureRecord>       history;
  final List<List<FactureRecord>> historyStack;

  const FactureEntity({
    required this.type,
    this.history      = const [],
    this.historyStack = const [],
  });

  double get total => history.fold(0, (s, r) => s + r.montant);

  FactureEntity copyWith({
    String?                    type,
    List<FactureRecord>?       history,
    List<List<FactureRecord>>? historyStack,
  }) =>
      FactureEntity(
        type:         type         ?? this.type,
        history:      history      ?? this.history,
        historyStack: historyStack ?? this.historyStack,
      );

  Map<String, dynamic> toMap() => {
        'type':    type,
        'history': history.map((r) => r.toMap()).toList(),
        'historyStack':
            historyStack.map((s) => s.map((r) => r.toMap()).toList()).toList(),
      };

  factory FactureEntity.fromMap(Map<String, dynamic> m) => FactureEntity(
        type: m['type']?.toString() ?? '',
        history: ((m['history'] as List?) ?? [])
            .map((e) => FactureRecord.fromMap(Map<String, dynamic>.from(e)))
            .toList(),
        historyStack: ((m['historyStack'] as List?) ?? [])
            .map((s) => (s as List)
                .map((e) =>
                    FactureRecord.fromMap(Map<String, dynamic>.from(e)))
                .toList())
            .toList(),
      );
}
