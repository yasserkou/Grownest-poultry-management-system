class FacturesModel {
  final String type;
  final List<Map<String, dynamic>> history;
  final List<dynamic> historyStack;

  const FacturesModel({
    required this.type,
    required this.history,
    required this.historyStack,
  });

  factory FacturesModel.fromMap(Map<String, dynamic> map) => FacturesModel(
        type: map['type']?.toString() ?? '',
        history: List<Map<String, dynamic>>.from(map['history'] ?? []),
        historyStack: List.from(map['historyStack'] ?? []),
      );

  Map<String, dynamic> toMap() => {
        'type': type,
        'history': history,
        'historyStack': historyStack,
      };
}
