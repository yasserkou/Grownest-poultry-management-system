class Depense {
  final String? id;
  final String type;
  final String name;
  final String lot;
  final double price;
  final double quantity;
  final String date;

  const Depense({
    this.id,
    required this.type,
    required this.name,
    required this.lot,
    required this.price,
    required this.quantity,
    required this.date,
  });
}
