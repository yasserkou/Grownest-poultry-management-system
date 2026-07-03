class Vente {
  final String id;
  final String lotNom;
  final int quantity;
  final double price;
  final double total;
  final String date;

  const Vente({
    required this.id,
    required this.lotNom,
    required this.quantity,
    required this.price,
    required this.total,
    required this.date,
  });
}
