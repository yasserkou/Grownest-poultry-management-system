import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../core/base/optimistic_notifier.dart';
import '../../data/datasources/settings_local_ds.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../domain/entities/settings_entity.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/usecases/get_settings_usecase.dart';
import '../../domain/usecases/update_backup_usecase.dart';
import '../../domain/usecases/update_language_usecase.dart';
import '../../domain/usecases/update_notifications_usecase.dart';
import '../../domain/usecases/update_privacy_usecase.dart';

// ─── Infrastructure ──────────────────────────────────────────

final settingsLocalDsProvider = Provider<SettingsLocalDataSource>((ref) =>
    SettingsLocalDataSource(ref.watch(localStorageProvider)));

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) =>
    SettingsRepositoryImpl(ref.watch(settingsLocalDsProvider)));

// ─── UseCase Providers ────────────────────────────────────────

final getSettingsUseCaseProvider = Provider<GetSettingsUseCase>((ref) =>
    GetSettingsUseCase(ref.watch(settingsRepositoryProvider)));

final updateBackupUseCaseProvider = Provider<UpdateBackupUseCase>((ref) =>
    UpdateBackupUseCase(ref.watch(settingsRepositoryProvider)));

final updateLanguageUseCaseProvider = Provider<UpdateLanguageUseCase>((ref) =>
    UpdateLanguageUseCase(ref.watch(settingsRepositoryProvider)));

final updateNotificationsUseCaseProvider =
    Provider<UpdateNotificationsUseCase>((ref) =>
        UpdateNotificationsUseCase(ref.watch(settingsRepositoryProvider)));

final updatePrivacyUseCaseProvider = Provider<UpdatePrivacyUseCase>((ref) =>
    UpdatePrivacyUseCase(ref.watch(settingsRepositoryProvider)));

// ─── Notifier ────────────────────────────────────────────────

final settingsNotifierProvider =
    NotifierProvider<SettingsNotifier, SettingsEntity>(SettingsNotifier.new);

/// SettingsNotifier — extends BaseOptimisticNotifier (نفس النمط كـ AlertsNotifier)
/// ✅ build() يُحمّل مباشرة من GetSettingsUseCase — لا load() من UI
/// ✅ كل عملية عبر optimisticUpdate مع rollback
/// ✅ لا ref.read(repository) أو DS داخل الـ class
class SettingsNotifier extends BaseOptimisticNotifier<SettingsEntity> {
  // ── Tags ─────────────────────────────────────────────────
  static const _tagBackup        = 'SettingsNotifier.autoBackup';
  static const _tagLanguage      = 'SettingsNotifier.language';
  static const _tagPushNotif     = 'SettingsNotifier.pushNotif';
  static const _tagEmailNotif    = 'SettingsNotifier.emailNotif';
  static const _tagLocation      = 'SettingsNotifier.location';
  static const _tagAnalytics     = 'SettingsNotifier.analytics';

  // ── build(): يقرأ من GetSettingsUseCase فوراً ─────────────
  // ✅ لا load() من initState — الـ Notifier يُحمّل نفسه
  @override
  SettingsEntity build() =>
      ref.read(getSettingsUseCaseProvider).call();

  // ── Accessors ─────────────────────────────────────────────
  UpdateBackupUseCase        get _backup =>
      ref.read(updateBackupUseCaseProvider);
  UpdateLanguageUseCase      get _lang   =>
      ref.read(updateLanguageUseCaseProvider);
  UpdateNotificationsUseCase get _notif  =>
      ref.read(updateNotificationsUseCaseProvider);
  UpdatePrivacyUseCase       get _priv   =>
      ref.read(updatePrivacyUseCaseProvider);

  // ── AUTO BACKUP ───────────────────────────────────────────
  Future<void> setAutoBackup(bool value) => optimisticUpdate(
    tag:        _tagBackup,
    optimistic: () => state = state.copyWith(autoBackup: value),
    persist:    () => _backup.call(value),
    rollback:   (prev) => state = prev,
  );

  // ── LANGUAGE ──────────────────────────────────────────────
  Future<void> setLang(String value) => optimisticUpdate(
    tag:        _tagLanguage,
    optimistic: () => state = state.copyWith(language: value),
    persist:    () => _lang.call(value),
    rollback:   (prev) => state = prev,
  );

  // ── PUSH NOTIFICATION ─────────────────────────────────────
  Future<void> setPushNotif(bool value) => optimisticUpdate(
    tag:        _tagPushNotif,
    optimistic: () => state = state.copyWith(pushNotif: value),
    persist:    () => _notif.call(
      pushNotif:  value,
      emailNotif: state.emailNotif,
    ),
    rollback: (prev) => state = prev,
  );

  // ── EMAIL NOTIFICATION ────────────────────────────────────
  Future<void> setEmailNotif(bool value) => optimisticUpdate(
    tag:        _tagEmailNotif,
    optimistic: () => state = state.copyWith(emailNotif: value),
    persist:    () => _notif.call(
      pushNotif:  state.pushNotif,
      emailNotif: value,
    ),
    rollback: (prev) => state = prev,
  );

  // ── LOCATION ──────────────────────────────────────────────
  Future<void> setLocation(bool value) => optimisticUpdate(
    tag:        _tagLocation,
    optimistic: () => state = state.copyWith(location: value),
    persist:    () => _priv.call(
      location:  value,
      analytics: state.analytics,
    ),
    rollback: (prev) => state = prev,
  );

  // ── ANALYTICS ─────────────────────────────────────────────
  Future<void> setAnalytics(bool value) => optimisticUpdate(
    tag:        _tagAnalytics,
    optimistic: () => state = state.copyWith(analytics: value),
    persist:    () => _priv.call(
      location:  state.location,
      analytics: value,
    ),
    rollback: (prev) => state = prev,
  );

  // ── RESET (on user change) ────────────────────────────────
  void resetForNewUser() {
    clearActiveOperations();
    state = const SettingsEntity();
  }
}
