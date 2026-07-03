import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../core/constants/api_constants.dart';

/// ─────────────────────────────────────────────────────────────
/// BreedType — { id, name } من /api/tracking/breed-types/
/// ─────────────────────────────────────────────────────────────
class BreedTypeEntity {
  final int    id;
  final String name;

  const BreedTypeEntity({required this.id, required this.name});

  factory BreedTypeEntity.fromMap(Map<String, dynamic> m) => BreedTypeEntity(
        id:   (m['id'] as num?)?.toInt() ?? 0,
        name: m['name']?.toString() ?? '',
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is BreedTypeEntity && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class BreedTypesNotifier extends Notifier<List<BreedTypeEntity>> {
  @override
  List<BreedTypeEntity> build() {
    // يبدأ بقائمة فارغة ويُحمَّل من backend عند أول استخدام للشاشة
    Future.microtask(loadFromServer);
    return const [];
  }

  bool _loading = false;

  /// GET /api/tracking/breed-types/ — الأنواع يديرها الأدمن من لوحة التحكم
  Future<void> loadFromServer() async {
    if (_loading) return;
    _loading = true;
    try {
      final api  = ref.read(apiClientProvider);
      final data = await api.get(ApiConstants.breedTypes);
      final list = (data is List)
          ? data.map((e) => Map<String, dynamic>.from(e as Map)).toList()
          : <Map<String, dynamic>>[];
      state = list.map(BreedTypeEntity.fromMap).toList();
    } catch (e) {
      debugPrint('BreedTypesNotifier.loadFromServer error: $e');
    } finally {
      _loading = false;
    }
  }

  List<BreedTypeEntity> get types => state;
}

final breedTypesProvider =
    NotifierProvider<BreedTypesNotifier, List<BreedTypeEntity>>(
        BreedTypesNotifier.new);
