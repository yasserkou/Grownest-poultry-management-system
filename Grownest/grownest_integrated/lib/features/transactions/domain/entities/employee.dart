class SalaryRecord {
  final String date;
  final double montant;
  const SalaryRecord({required this.date, required this.montant});

  Map<String, dynamic> toMap() => {'date': date, 'montant': montant};
  factory SalaryRecord.fromMap(Map<String, dynamic> m) => SalaryRecord(
        date:    m['date']?.toString() ?? '',
        montant: (m['montant'] as num?)?.toDouble() ?? 0,
      );
}

class EmployeeEntity {
  final String             id;
  final String             nom;
  final String             prenom;
  final String             metier;
  final List<SalaryRecord> history;
  final List<List<SalaryRecord>> historyStack;

  const EmployeeEntity({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.metier,
    this.history      = const [],
    this.historyStack = const [],
  });

  EmployeeEntity copyWith({
    String?                   id,
    String?                   nom,
    String?                   prenom,
    String?                   metier,
    List<SalaryRecord>?       history,
    List<List<SalaryRecord>>? historyStack,
  }) =>
      EmployeeEntity(
        id:           id           ?? this.id,
        nom:          nom          ?? this.nom,
        prenom:       prenom       ?? this.prenom,
        metier:       metier       ?? this.metier,
        history:      history      ?? this.history,
        historyStack: historyStack ?? this.historyStack,
      );

  double get totalSalary =>
      history.fold(0, (sum, r) => sum + r.montant);

  Map<String, dynamic> toMap() => {
        'id':     id,
        'nom':    nom,
        'prenom': prenom,
        'metier': metier,
        'history': history.map((r) => r.toMap()).toList(),
        'historyStack': historyStack
            .map((s) => s.map((r) => r.toMap()).toList())
            .toList(),
      };

  factory EmployeeEntity.fromMap(Map<String, dynamic> m) => EmployeeEntity(
        id:     m['id']?.toString()     ?? '',
        nom:    m['nom']?.toString()    ?? '',
        prenom: m['prenom']?.toString() ?? '',
        metier: m['metier']?.toString() ?? '',
        history: ((m['history'] as List?) ?? [])
            .map((e) => SalaryRecord.fromMap(Map<String, dynamic>.from(e)))
            .toList(),
        historyStack: ((m['historyStack'] as List?) ?? [])
            .map((s) => (s as List)
                .map((e) =>
                    SalaryRecord.fromMap(Map<String, dynamic>.from(e)))
                .toList())
            .toList(),
      );
}
