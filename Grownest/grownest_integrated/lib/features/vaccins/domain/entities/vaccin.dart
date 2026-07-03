class Vaccin {
  final String name;
  final String lot;
  final int day;
  final String status; // "À faire" | "Fait" | "deleted"

  const Vaccin({
    required this.name,
    required this.lot,
    required this.day,
    required this.status,
  });

  bool get isDone => status == 'Fait';
  bool get isDeleted => status == 'deleted';
  bool get isPending => status == 'À faire';
}
