class VenteModel {
  final String id;
  final String nom;
  final int nombre;
  final double prix;
  final String date;

  const VenteModel({
    required this.id,
    required this.nom,
    required this.nombre,
    required this.prix,
    required this.date,
  });

  factory VenteModel.fromMap(Map<String, dynamic> map) => VenteModel(
        id: map['id']?.toString() ?? '',
        nom: map['nom']?.toString() ?? '',
        nombre: (map['nombre'] as num?)?.toInt() ?? 0,
        prix: (map['prix'] as num?)?.toDouble() ?? 0,
        date: map['date']?.toString() ?? '',
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'nom': nom,
        'nombre': nombre,
        'prix': prix,
        'date': date,
      };
}
