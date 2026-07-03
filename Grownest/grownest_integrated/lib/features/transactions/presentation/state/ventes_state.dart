import '../../domain/entities/vente_entity.dart';

class VentesState {
  final List<VenteEntity> ventes;
  final bool    isLoading;
  final String? error;

  const VentesState({
    this.ventes    = const [],
    this.isLoading = false,
    this.error,
  });

  const VentesState.initial()
      : ventes    = const [],
        isLoading = false,
        error     = null;

  VentesState copyWith({
    List<VenteEntity>? ventes,
    bool?   isLoading,
    String? error,
  }) =>
      VentesState(
        ventes:    ventes    ?? this.ventes,
        isLoading: isLoading ?? this.isLoading,
        error:     error,
      );
}
