abstract class FacturesRepository {
  Future<List<Map<String, dynamic>>> getFactures();

  /// يُرجع المبلغ المضاف — UseCase يستخدمه لتحديث Finance
  Future<double> addFacture(int index, double montant);

  /// يُرجع المبلغ المُلغى — UseCase يستخدمه لـ removeLoss
  Future<double> undoFacture(int index);

  /// يُرجع المجموع المُعاد — UseCase يستخدمه لـ removeLoss
  Future<double> resetFacture(int index);

  Future<void> syncUser();
}
