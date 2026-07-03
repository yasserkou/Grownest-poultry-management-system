class HangarEntity {
  final String id;
  final int?   backendId;
  final String nom;
  final int    capacite;
  final bool   isFull;

  const HangarEntity({
    required this.id,
    this.backendId,
    required this.nom,
    this.capacite = 0,
    this.isFull   = false,
  });

  HangarEntity copyWith({
    String? id,
    int?    backendId,
    String? nom,
    int?    capacite,
    bool?   isFull,
  }) =>
      HangarEntity(
        id:        id        ?? this.id,
        backendId: backendId ?? this.backendId,
        nom:       nom       ?? this.nom,
        capacite:  capacite  ?? this.capacite,
        isFull:    isFull    ?? this.isFull,
      );

  Map<String, dynamic> toMap() => {
    'id':        id,
    if (backendId != null) 'backendId': backendId,
    'nom':       nom,
    'capacite':  capacite,
    'isFull':    isFull,
  };

  factory HangarEntity.fromMap(Map<String, dynamic> m) => HangarEntity(
    id:        m['id']?.toString() ?? '',
    backendId: (m['backendId'] as num?)?.toInt(),
    nom:       m['nom']?.toString() ?? '',
    capacite:  (m['capacite'] as num?)?.toInt() ?? 0,
    isFull:    m['isFull'] == true || m['is_full'] == true,
  );

  factory HangarEntity.fromApiMap(Map<String, dynamic> m) => HangarEntity(
    id:        m['id']?.toString() ?? '',
    backendId: (m['id'] as num?)?.toInt(),
    nom:       m['nom']?.toString() ?? '',
    capacite:  (m['capacite'] as num?)?.toInt() ?? 0,
    isFull:    m['is_full'] == true,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is HangarEntity && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
