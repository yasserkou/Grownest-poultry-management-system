import '../repositories/settings_repository.dart';

// ============================================================
// UPDATE PRIVACY USE CASE
// Saves location + analytics preferences together.
// ============================================================

class UpdatePrivacyUseCase {
  final SettingsRepository _repository;
  const UpdatePrivacyUseCase(this._repository);

  Future<void> call({required bool location, required bool analytics}) async {
    await _repository.saveLocation(location);
    await _repository.saveAnalytics(analytics);
  }
}
