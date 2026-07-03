import 'food_entity.dart';

class PouletEntity {
  final String         id;
  final int?           backendId;   // ← ID الحقيقي من backend
  final String         userId;
  final String         nom;
  final int            nombre;
  final int            morts;
  final double         mortPercentage;
  final double         prix;
  final String         date;
  final int            jour;
  final String?        breed;
  final int?           breedId;
  final String?        hangarId;
  final String?        hangarNom;
  final bool           addedToVentes;
  final int            sold;
  final int            bonus;
  final double         soldAmount;
  final double         bonusAmount;
  final List<VaccinRecord> vaccins;
  final List<FoodEntity>   foods;

  const PouletEntity({
    required this.id,
    this.backendId,
    required this.userId,
    required this.nom,
    required this.nombre,
    required this.morts,
    required this.mortPercentage,
    required this.prix,
    required this.date,
    required this.jour,
    this.breed,
    this.breedId,
    this.hangarId,
    this.hangarNom,
    this.addedToVentes = false,
    this.sold          = 0,
    this.bonus         = 0,
    this.soldAmount    = 0,
    this.bonusAmount   = 0,
    this.vaccins       = const [],
    this.foods         = const [],
  });

  int  get restants      => nombre - morts;
  int  get vivants       => (nombre - morts).clamp(0, nombre);
  bool get isFullyCycled => jour >= 45;

  PouletEntity copyWith({
    String? id, int? backendId, String? userId, String? nom,
    int? nombre, int? morts, double? mortPercentage, double? prix,
    String? date, int? jour, String? breed, int? breedId,
    String? hangarId, String? hangarNom,
    bool? addedToVentes, int? sold, int? bonus,
    double? soldAmount, double? bonusAmount,
    List<VaccinRecord>? vaccins, List<FoodEntity>? foods,
  }) => PouletEntity(
    id:             id             ?? this.id,
    backendId:      backendId      ?? this.backendId,
    userId:         userId         ?? this.userId,
    nom:            nom            ?? this.nom,
    nombre:         nombre         ?? this.nombre,
    morts:          morts          ?? this.morts,
    mortPercentage: mortPercentage ?? this.mortPercentage,
    prix:           prix           ?? this.prix,
    date:           date           ?? this.date,
    jour:           jour           ?? this.jour,
    breed:          breed          ?? this.breed,
    breedId:        breedId        ?? this.breedId,
    hangarId:       hangarId       ?? this.hangarId,
    hangarNom:      hangarNom      ?? this.hangarNom,
    addedToVentes:  addedToVentes  ?? this.addedToVentes,
    sold:           sold           ?? this.sold,
    bonus:          bonus          ?? this.bonus,
    soldAmount:     soldAmount     ?? this.soldAmount,
    bonusAmount:    bonusAmount    ?? this.bonusAmount,
    vaccins:        vaccins        ?? this.vaccins,
    foods:          foods          ?? this.foods,
  );

  Map<String, dynamic> toMap() => {
    'id':             id,
    if (backendId != null) 'backendId': backendId,
    'userId':         userId,
    'nom':            nom,
    'nombre':         nombre,
    'morts':          morts,
    'mortPercentage': mortPercentage,
    'prix':           prix,
    'date':           date,
    'jour':           jour,
    if (breed     != null) 'breed':     breed,
    if (breedId   != null) 'breedId':   breedId,
    if (hangarId  != null) 'hangarId':  hangarId,
    if (hangarNom != null) 'hangarNom': hangarNom,
    'addedToVentes': addedToVentes,
    'sold':          sold,
    'bonus':         bonus,
    'soldAmount':    soldAmount,
    'bonusAmount':   bonusAmount,
    'vaccins': vaccins.map((v) => v.toMap()).toList(),
    'foods':   foods.map((f) => f.toMap()).toList(),
  };

  factory PouletEntity.fromMap(Map<String, dynamic> m) => PouletEntity(
    id:             m['id']?.toString()              ?? '',
    backendId:      (m['backendId'] as num?)?.toInt(),
    userId:         m['userId']?.toString()          ?? '',
    nom:            m['nom']?.toString()             ?? '',
    nombre:         (m['nombre']   as num?)?.toInt()    ?? 0,
    morts:          (m['morts']    as num?)?.toInt()    ?? 0,
    mortPercentage: (m['mortPercentage'] as num?)?.toDouble() ?? 0,
    prix:           (m['prix']     as num?)?.toDouble() ?? 0,
    date:           m['date']?.toString()            ?? '',
    jour:           (m['jour']     as num?)?.toInt()    ?? 0,
    breed:          m['breed']?.toString(),
    breedId:        (m['breedId']  as num?)?.toInt(),
    hangarId:       m['hangarId']?.toString(),
    hangarNom:      m['hangarNom']?.toString(),
    addedToVentes:  m['addedToVentes'] == true,
    sold:           (m['sold']     as num?)?.toInt()    ?? 0,
    bonus:          (m['bonus']    as num?)?.toInt()    ?? 0,
    soldAmount:     (m['soldAmount']  as num?)?.toDouble() ?? 0,
    bonusAmount:    (m['bonusAmount'] as num?)?.toDouble() ?? 0,
    vaccins: (m['vaccins'] as List? ?? [])
        .map((v) => VaccinRecord.fromMap(Map<String, dynamic>.from(v)))
        .toList(),
    foods: (m['foods'] as List? ?? [])
        .map((f) => FoodEntity.fromMap(Map<String, dynamic>.from(f)))
        .toList(),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is PouletEntity && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

// ── VaccinRecord ─────────────────────────────────────────────
class VaccinRecord {
  final String  id;
  final String  lotId;
  final String  name;
  final int     scheduledDay;
  final bool    isDone;
  final String? dateDone;

  const VaccinRecord({
    required this.id,
    required this.lotId,
    required this.name,
    required this.scheduledDay,
    this.isDone   = false,
    this.dateDone,
  });

  bool get isPending => !isDone;
  String get statusLabel => isDone ? 'Fait' : 'En attente';

  VaccinRecord copyWith({
    String? id, String? lotId, String? name,
    int? scheduledDay, bool? isDone, String? dateDone,
  }) => VaccinRecord(
    id:           id           ?? this.id,
    lotId:        lotId        ?? this.lotId,
    name:         name         ?? this.name,
    scheduledDay: scheduledDay ?? this.scheduledDay,
    isDone:       isDone       ?? this.isDone,
    dateDone:     dateDone     ?? this.dateDone,
  );

  Map<String, dynamic> toMap() => {
    'id':           id,
    'lotId':        lotId,
    'name':         name,
    'scheduledDay': scheduledDay,
    'isDone':       isDone,
    if (dateDone != null) 'dateDone': dateDone,
  };

  factory VaccinRecord.fromMap(Map<String, dynamic> m) => VaccinRecord(
    id:           m['id']?.toString()   ?? '',
    lotId:        m['lotId']?.toString() ?? '',
    name:         m['name']?.toString() ?? '',
    scheduledDay: (m['scheduledDay'] as num?)?.toInt() ?? 0,
    isDone:       m['isDone'] == true || m['is_done'] == true,
    dateDone:     m['dateDone']?.toString() ?? m['date_done']?.toString(),
  );
}
