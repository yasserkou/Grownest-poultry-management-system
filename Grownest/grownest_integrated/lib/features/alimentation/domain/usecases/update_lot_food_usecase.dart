import '../../../poulets/domain/repositories/poulet_repository.dart';

/// يُحدّث lot في PouletRepository بعد تعديل foods
/// AlimentationNotifier يستدعيه بدل pouletNotifierProvider.notifier
class UpdateLotFoodUseCase {
  final PouletRepository _repository;
  const UpdateLotFoodUseCase(this._repository);

  Future<void> call(Map<String, dynamic> updatedLot) =>
      _repository.updateLotByNom(updatedLot);
}
