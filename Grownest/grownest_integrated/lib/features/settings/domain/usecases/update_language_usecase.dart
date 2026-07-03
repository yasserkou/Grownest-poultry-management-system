import '../repositories/settings_repository.dart';

// ============================================================
// UPDATE LANGUAGE USE CASE
// Saves language code ('en' | 'fr' | 'ar').
// ============================================================

class UpdateLanguageUseCase {
  final SettingsRepository _repository;
  const UpdateLanguageUseCase(this._repository);

  Future<void> call(String languageCode) =>
      _repository.saveLang(languageCode);
}
