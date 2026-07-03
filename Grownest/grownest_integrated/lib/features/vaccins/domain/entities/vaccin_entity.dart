// ============================================================
// VACCIN ENTITY — Domain layer pure object
// No Flutter. No Map. No storage logic.
// ============================================================

class VaccinEntity {
  final String  id;           // "${lotId}_${scheduledDay}"
  final String  lotId;        // lot nom
  final String  name;
  final int     scheduledDay;
  final bool    isDone;
  final bool    isDeleted;
  final String? dateDone;

  const VaccinEntity({
    required this.id,
    required this.lotId,
    required this.name,
    required this.scheduledDay,
    this.isDone    = false,
    this.isDeleted = false,
    this.dateDone,
  });

  bool   get isPending   => !isDone && !isDeleted;
  String get statusLabel => isDone ? 'Fait' : 'À faire';

  VaccinEntity copyWith({
    String?  id,
    String?  lotId,
    String?  name,
    int?     scheduledDay,
    bool?    isDone,
    bool?    isDeleted,
    String?  dateDone,
  }) => VaccinEntity(
    id:           id           ?? this.id,
    lotId:        lotId        ?? this.lotId,
    name:         name         ?? this.name,
    scheduledDay: scheduledDay ?? this.scheduledDay,
    isDone:       isDone       ?? this.isDone,
    isDeleted:    isDeleted    ?? this.isDeleted,
    dateDone:     dateDone     ?? this.dateDone,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is VaccinEntity && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
