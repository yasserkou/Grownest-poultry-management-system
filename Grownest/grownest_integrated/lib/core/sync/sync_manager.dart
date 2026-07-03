import '../network/network_checker.dart';
import 'sync_queue.dart';

class SyncManager {
  final SyncQueue _queue;
  bool _isSyncing = false;
  static const int _maxRetries=5, _baseMs=1000, _maxMs=30000;
  SyncManager(this._queue);
  bool get hasPending => _queue.hasItems;
  int  get pendingCount => _queue.pending.length;

  Future<void> syncIfNeeded() async {
    if (_queue.isEmpty || _isSyncing) return;
    final online = await NetworkChecker.isConnected();
    if (!online) return;
    _isSyncing = true;
    try { await _flush(); } finally { _isSyncing = false; }
  }

  Future<void> _flush() async {
    final ops = List.from(_queue.pending);
    for (final op in ops) {
      if (op.retryCount >= _maxRetries) { _queue.dequeue(op.id); continue; }
      if (await _syncOp(op)) { _queue.dequeue(op.id); }
      else {
        _queue.incrementRetry(op.id);
        final delay = (_baseMs*(1<<op.retryCount)).clamp(0, _maxMs);
        await Future.delayed(Duration(milliseconds: delay));
      }
    }
  }
  // Replace body with: final r = await ApiClient.post('/sync/', op.toMap()); return r.statusCode < 300;
  Future<bool> _syncOp(QueuedOperation op) async => true;
  void clearQueue() => _queue.clear();
}
