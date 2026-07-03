import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../core/base/optimistic_notifier.dart';
import '../../data/datasources/depenses_local_ds.dart';
import '../../data/datasources/depenses_remote_ds.dart';

// ── Entity ───────────────────────────────────────────────────
class DepenseEntity {
  final int?   id;       // backend ID
  final String type, name, date;
  final double price, quantity;
  final String? lot;

  const DepenseEntity({
    this.id,
    required this.type,
    required this.name,
    required this.price,
    required this.quantity,
    required this.date,
    this.lot,
  });

  double get total => price * quantity;

  factory DepenseEntity.fromMap(Map<String, dynamic> m) => DepenseEntity(
    id:       (m['id'] as num?)?.toInt(),
    type:     m['type']?.toString()     ?? '',
    name:     m['name']?.toString()     ?? '',
    price:    _d(m['price'])            ?? 0,
    quantity: _d(m['quantity'])         ?? 1,
    date:     m['date']?.toString()     ?? '',
    lot:      m['lot']?.toString(),
  );

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'type':     type,
    'name':     name,
    'price':    price,
    'quantity': quantity,
    'date':     date,
    if (lot != null) 'lot': lot,
  };

  static double? _d(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }
}

// ── State ────────────────────────────────────────────────────
class DepensesState {
  final List<DepenseEntity> depenses;
  final bool isLoading;
  const DepensesState({this.depenses = const [], this.isLoading = false});
  DepensesState copyWith({List<DepenseEntity>? depenses, bool? isLoading}) =>
      DepensesState(
          depenses:  depenses  ?? this.depenses,
          isLoading: isLoading ?? this.isLoading);
}

// ── Providers ─────────────────────────────────────────────────
final depensesRemoteDsProvider = Provider<DepensesRemoteDataSource>((ref) =>
    DepensesRemoteDataSource(ref.watch(apiClientProvider)));

final depensesNotifierProvider =
    NotifierProvider<DepensesNotifier, DepensesState>(DepensesNotifier.new);

// ── Notifier ──────────────────────────────────────────────────
class DepensesNotifier extends BaseOptimisticNotifier<DepensesState> {
  @override
  DepensesState build() => const DepensesState();

  DepensesLocalDataSource  get _local  => ref.read(depensesLocalDsProvider);
  DepensesRemoteDataSource get _remote => ref.read(depensesRemoteDsProvider);

  // ── LOAD — remote-first ───────────────────────────────────
  Future<void> load() async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true);

    try {
      // 1. تجلب من backend
      final remoteList = await _remote.getDepenses();
      final entities   = remoteList.map(DepenseEntity.fromMap).toList();
      // 2. نحدث الـ local cache
      for (final m in remoteList) {
        _local.addDepense(m);
      }
      state = DepensesState(depenses: entities);
    } catch (e) {
      debugPrint('DepensesNotifier.load remote failed, using local: $e');
      // Fallback: local cache
      final local = _local.loadAll().map(DepenseEntity.fromMap).toList();
      state = DepensesState(depenses: local);
    }
  }

  // ── ADD — POST backend + local ─────────────────────────────
  Future<void> addDepense(Map<String, dynamic> card) async {
    final tempEntity = DepenseEntity.fromMap({
      ...card,
      'date': card['date'] ?? DateTime.now().toIso8601String(),
    });

    DepenseEntity? saved;

    await optimisticUpdate(
      tag:        'depenses_add',
      guarded:    false,
      optimistic: () =>
          state = state.copyWith(depenses: [tempEntity, ...state.depenses]),
      persist: () async {
        try {
          final created = await _remote.createDepense({
            'type':     card['type']     ?? 'Autre',
            'name':     card['name']     ?? '',
            'lot':      card['lot']      ?? '',
            'price':    card['price']    ?? 0,
            'quantity': card['quantity'] ?? 1,
          });
          saved = DepenseEntity.fromMap(created);
          _local.addDepense(created);
        } catch (e) {
          debugPrint('DepensesNotifier.addDepense remote failed: $e');
          // Garde locale uniquement
          _local.addDepense(card);
        }
      },
      rollback: (prev) => state = prev,
    );

    // Remplacer le temp par le vrai si backend a répondu
    if (saved != null) {
      final updated = state.depenses
          .map((d) => identical(d, tempEntity) ? saved! : d)
          .toList();
      state = state.copyWith(depenses: updated);
    }
  }

  // ── DELETE ─────────────────────────────────────────────────
  Future<void> deleteAtIndexes(List<int> indexes) async {
    final sorted = [...indexes]..sort((b, a) => a.compareTo(b));
    final list   = [...state.depenses];

    // Collect backend IDs before removing
    final backendIds = sorted
        .where((i) => i >= 0 && i < list.length && list[i].id != null)
        .map((i) => list[i].id!)
        .toList();

    for (final i in sorted) {
      if (i >= 0 && i < list.length) list.removeAt(i);
    }

    await optimisticUpdate(
      tag:        'depenses_delete',
      optimistic: () => state = state.copyWith(depenses: list),
      persist: () async {
        for (final id in backendIds) {
          try {
            await _remote.deleteDepense(id);
          } catch (e) {
            debugPrint('DepensesNotifier.deleteDepense $id failed: $e');
          }
        }
        _local.deleteAtIndexes(indexes);
      },
      rollback: (prev) => state = prev,
    );
  }

  void resetForNewUser() {
    clearActiveOperations();
    state = const DepensesState();
  }
}
