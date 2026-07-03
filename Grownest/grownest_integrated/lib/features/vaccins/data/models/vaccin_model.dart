// ============================================================
// VACCIN MODEL — Data layer
// يدعم كلاً من:
//   - Local storage format (القديم): { id, lot(String), name, day, status }
//   - Backend API format (الجديد):   { id, vaccin_id, lot(int), name, scheduled_day, is_done, is_deleted, date_done }
// ============================================================

class VaccinModel {
  final String  id;
  final String  lotId;       // String (nom) في local، نحوّله من int عند API
  final int?    backendId;   // ID الحقيقي من الـ backend لعمليات PATCH/DELETE
  final String  name;
  final int     scheduledDay;
  final bool    isDone;
  final bool    isDeleted;
  final String? dateDone;

  const VaccinModel({
    required this.id,
    required this.lotId,
    this.backendId,
    required this.name,
    required this.scheduledDay,
    required this.isDone,
    required this.isDeleted,
    this.dateDone,
  });

  // ── من Local Storage (format قديم) ───────────────────────
  factory VaccinModel.fromLocalMap(Map<String, dynamic> m) {
    final lotId = m['lot']?.toString() ?? '';
    final day   = (m['scheduledDay'] ?? m['day'] as num?)?.toInt() ?? 0;
    return VaccinModel(
      id:           m['id']?.toString() ?? '${lotId}_$day',
      lotId:        lotId,
      backendId:    (m['backendId'] as num?)?.toInt(),
      name:         m['name']?.toString() ?? '',
      scheduledDay: day,
      isDone:       m['isDone'] == true || m['status'] == 'Fait',
      isDeleted:    m['isDeleted'] == true || m['status'] == 'deleted',
      dateDone:     m['dateDone']?.toString(),
    );
  }

  // ── من Backend API response ───────────────────────────────
  factory VaccinModel.fromApiMap(Map<String, dynamic> m, {String? lotNom}) {
    final backendId = (m['id'] as num?)?.toInt();
    return VaccinModel(
      id:           m['vaccin_id']?.toString() ?? '${lotNom}_${m['scheduled_day']}',
      lotId:        lotNom ?? m['lot']?.toString() ?? '',
      backendId:    backendId,
      name:         m['name']?.toString() ?? '',
      scheduledDay: (m['scheduled_day'] as num?)?.toInt() ?? 0,
      isDone:       m['is_done'] == true,
      isDeleted:    m['is_deleted'] == true,
      dateDone:     m['date_done']?.toString(),
    );
  }

  // ── Backward compat ───────────────────────────────────────
  factory VaccinModel.fromMap(Map<String, dynamic> m) {
    // تحديد format تلقائياً
    if (m.containsKey('scheduled_day') || m.containsKey('is_done')) {
      return VaccinModel.fromApiMap(m);
    }
    return VaccinModel.fromLocalMap(m);
  }

  // ── إلى Local Storage ─────────────────────────────────────
  Map<String, dynamic> toMap() => {
    'id':           id,
    'lot':          lotId,
    if (backendId != null) 'backendId': backendId,
    'name':         name,
    'scheduledDay': scheduledDay,
    'isDone':       isDone,
    'isDeleted':    isDeleted,
    if (dateDone != null) 'dateDone': dateDone,
  };
}
