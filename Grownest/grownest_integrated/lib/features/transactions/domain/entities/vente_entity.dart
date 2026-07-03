class VenteEntity {
  final String id;
  final String nom;
  final int    nombre;
  final double prix;
  final String date;
  final bool   addedToVentes;

  const VenteEntity({
    required this.id,
    required this.nom,
    required this.nombre,
    required this.prix,
    required this.date,
    this.addedToVentes = false,
  });

  Map<String, dynamic> toMap() => {
    'id':            id,
    'nom':           nom,
    'nombre':        nombre,
    'prix':          prix,
    'date':          date,
    'addedToVentes': addedToVentes,
  };

  factory VenteEntity.fromMap(Map<String, dynamic> m) => VenteEntity(
    id:            m['id']?.toString()    ?? '',
    nom:           m['nom']?.toString()   ?? '',
    nombre:        (m['nombre'] as num?)?.toInt()    ?? 0,
    prix:          (m['prix']   as num?)?.toDouble() ?? 0,
    date:          m['date']?.toString()  ?? '',
    addedToVentes: m['addedToVentes'] == true,
  );
}
