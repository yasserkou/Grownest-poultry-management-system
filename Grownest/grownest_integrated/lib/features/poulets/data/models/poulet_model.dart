class PouletModel {
  final String? id;
  final String? userId;
  final String nom;
  final int nombre;
  final int morts;
  final double mortPercentage;
  final double prix;
  final String date;
  final int jour;
  final List<Map<String, dynamic>> vaccins;
  final List<Map<String, dynamic>>? foods;

  const PouletModel({
    this.id,
    this.userId,
    required this.nom,
    required this.nombre,
    required this.morts,
    required this.mortPercentage,
    required this.prix,
    required this.date,
    required this.jour,
    required this.vaccins,
    this.foods,
  });

  factory PouletModel.fromMap(Map<String, dynamic> map) => PouletModel(
        id: map['id']?.toString(),
        userId: map['userId']?.toString(),
        nom: map['nom']?.toString() ?? '',
        nombre: (map['nombre'] as num?)?.toInt() ?? 0,
        morts: (map['morts'] as num?)?.toInt() ?? 0,
        mortPercentage: (map['mortPercentage'] as num?)?.toDouble() ?? 0,
        prix: (map['prix'] as num?)?.toDouble() ?? 0,
        date: map['date']?.toString() ?? '',
        jour: (map['jour'] as num?)?.toInt() ?? 0,
        vaccins: List<Map<String, dynamic>>.from(map['vaccins'] ?? []),
        foods: map['foods'] != null
            ? List<Map<String, dynamic>>.from(map['foods'])
            : null,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'nom': nom,
        'nombre': nombre,
        'morts': morts,
        'mortPercentage': mortPercentage,
        'prix': prix,
        'date': date,
        'jour': jour,
        'vaccins': vaccins,
        if (foods != null) 'foods': foods,
      };
}
