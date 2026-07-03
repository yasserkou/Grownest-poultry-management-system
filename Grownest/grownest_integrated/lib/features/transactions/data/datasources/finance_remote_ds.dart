import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';

/// ─────────────────────────────────────────────────────────────
/// FinanceRemoteDataSource — /api/finance/ledger/
/// ─────────────────────────────────────────────────────────────
/// Backend FinanceLedger: { revenue, loss, profit }
class FinanceRemoteDataSource {
  final ApiClient _api;
  const FinanceRemoteDataSource(this._api);

  Future<Map<String, dynamic>> getLedger() async {
    final data = await _api.get(ApiConstants.financeLedger);
    return Map<String, dynamic>.from(data as Map);
  }

  /// action: add_revenue | add_loss | deduct_revenue | deduct_loss | reset
  Future<Map<String, dynamic>> adjustLedger(String action, {double? amount}) async {
    final body = <String, dynamic>{'action': action};
    if (amount != null) body['amount'] = amount;
    final data = await _api.post(ApiConstants.financeLedger, body: body);
    return Map<String, dynamic>.from(data as Map);
  }
}
