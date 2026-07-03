import '../../domain/entities/poulet.dart';

enum PouletStatus { initial, loading, loaded, error }

class PouletState {
  final PouletStatus      status;
  final List<PouletEntity> entities;
  final String?            error;

  const PouletState({
    this.status   = PouletStatus.initial,
    this.entities = const [],
    this.error,
  });

  const PouletState.initial()
      : status   = PouletStatus.initial,
        entities = const [],
        error    = null;

  const PouletState.loading()
      : status   = PouletStatus.loading,
        entities = const [],
        error    = null;

  bool get isLoading => status == PouletStatus.loading;
  bool get isLoaded  => status == PouletStatus.loaded;
  bool get hasError  => status == PouletStatus.error;

  PouletState copyWith({
    PouletStatus?       status,
    List<PouletEntity>? entities,
    String?             error,
  }) =>
      PouletState(
        status:   status   ?? this.status,
        entities: entities ?? this.entities,
        error:    error    ?? this.error,
      );
}
