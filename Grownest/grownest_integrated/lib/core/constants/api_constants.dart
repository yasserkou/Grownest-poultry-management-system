import '../config/env_config.dart';

/// ─────────────────────────────────────────────────────────────
/// ApiConstants — عناوين API للـ GrowNest backend
/// ─────────────────────────────────────────────────────────────
///
/// baseUrl يستخدم 10.0.2.2 للـ Android Emulator (بدلاً من localhost).
/// للجهاز الحقيقي: غيّر إلى IP الشبكة مثل http://192.168.1.X:8000
class ApiConstants {
  ApiConstants._();

  // ── Base URL ─────────────────────────────────────────────────
  /// Android Emulator → 10.0.2.2 يساوي localhost على الحاسوب
  static String get baseUrl => kEnvConfig.baseUrl;

  // ── Auth (Djoser + SimpleJWT) ────────────────────────────────
  static const String register        = '/api/auth/users/';
  static const String login           = '/api/auth/jwt/create/';
  static const String refreshToken    = '/api/auth/jwt/refresh/';
  static const String verifyToken     = '/api/auth/jwt/verify/';
  static const String logout          = '/api/auth/token/logout/';  // Djoser logout
  static const String djoserMe        = '/api/auth/users/me/';

  // ── Accounts ─────────────────────────────────────────────────
  static const String me              = '/api/accounts/me/';
  static const String meSettings      = '/api/accounts/me/settings/';
  static const String adminDashboard  = '/api/accounts/admin/dashboard/';
  static const String eleveurDashboard= '/api/accounts/eleveur/dashboard/';
  static const String clientDashboard = '/api/accounts/client/dashboard/';

  // ── Tracking ─────────────────────────────────────────────────
  static const String hangars         = '/api/tracking/hangars/';
  static String hangar(int id)        => '/api/tracking/hangars/$id/';
  static String hangarMarkFull(int id)=> '/api/tracking/hangars/$id/mark-full/';
  static String hangarClear(int id)   => '/api/tracking/hangars/$id/clear/';

  static const String lots            = '/api/tracking/lots/';
  static String lot(int id)           => '/api/tracking/lots/$id/';
  static String lotMortality(int id)  => '/api/tracking/lots/$id/mortality/';
  static String lotGenerateVaccins(int id) => '/api/tracking/lots/$id/generate-vaccins/';

  static const String vaccins         = '/api/tracking/vaccins/';
  static String vaccin(int id)        => '/api/tracking/vaccins/$id/';
  static String vaccinMarkDone(int id)=> '/api/tracking/vaccins/$id/mark-done/';

  static const String feed            = '/api/tracking/feed/';
  static String feedItem(int id)      => '/api/tracking/feed/$id/';
  static String feedConsume(int id)   => '/api/tracking/feed/$id/consume/';

  static const String breedTypes      = '/api/tracking/breed-types/';
  static const String vaccinTemplates = '/api/tracking/vaccination-templates/';

  // ── Finance ──────────────────────────────────────────────────
  static const String financeLedger   = '/api/finance/ledger/';
  static const String ventes          = '/api/finance/ventes/';
  static String vente(int id)         => '/api/finance/ventes/$id/';
  static const String depenses        = '/api/finance/depenses/';
  static String depense(int id)       => '/api/finance/depenses/$id/';

  // Factures: backend pk is the facture `type` (Eau|Gaz|Electricite), not an int id.
  static const String factures        = '/api/finance/factures/';
  static String facture(String type)  => '/api/finance/factures/$type/';
  static String factureEntry(String type) => '/api/finance/factures/$type/add-entry/';
  static String factureUndo(String type)  => '/api/finance/factures/$type/undo/';
  static String factureReset(String type) => '/api/finance/factures/$type/reset/';

  static const String employees       = '/api/finance/employees/';
  static String employee(int id)      => '/api/finance/employees/$id/';
  static String employeeSalary(int id)=> '/api/finance/employees/$id/add-salary/';
  static String employeeUndoSalary(int id) => '/api/finance/employees/$id/undo-salary/';
  static const String employeesReset  = '/api/finance/employees/reset/';

  static const String soldLots        = '/api/finance/sold-lots/';
  static String soldLot(int id)       => '/api/finance/sold-lots/$id/';
  static const String prixDepenses    = '/api/finance/prix-depenses/';
  static String prixDepense(int id)   => '/api/finance/prix-depenses/$id/';

  // ── Alert ────────────────────────────────────────────────────
  static const String alerts          = '/api/alert/alerts/';
  static String alert(int id)         => '/api/alert/alerts/$id/';
  static const String alertsReset     = '/api/alert/alerts/reset/';

  // ── Market ───────────────────────────────────────────────────
  static const String marketAds       = '/api/market/ads/';
  static String marketAd(int id)      => '/api/market/ads/$id/';
  static String marketAdToggleFavourite(int id) => '/api/market/ads/$id/toggle-favourite/';
  static const String favourites      = '/api/market/favourites/';

  // ── Timeouts ─────────────────────────────────────────────────
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
