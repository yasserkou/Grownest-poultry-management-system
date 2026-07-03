import 'dart:convert';
import 'package:flutter/foundation.dart';

class QueuedOperation {
  final String               id;
  final String               op;
  final Map<String, dynamic> data;
  final DateTime             queuedAt;
  int                        retryCount;
  QueuedOperation({required this.id, required this.op, required this.data, required this.queuedAt, this.retryCount = 0});
  Map<String, dynamic> toMap() => {'id':id,'op':op,'data':data,'queuedAt':queuedAt.toIso8601String(),'retryCount':retryCount};
  factory QueuedOperation.fromMap(Map<String,dynamic> m) => QueuedOperation(id:m['id']??'',op:m['op']??'',data:Map<String,dynamic>.from(m['data']??{}),queuedAt:DateTime.tryParse(m['queuedAt']??'')??DateTime.now(),retryCount:(m['retryCount'] as num?)?.toInt()??0);
}

class SyncQueue {
  final List<QueuedOperation> _operations = [];
  bool get isEmpty  => _operations.isEmpty;
  bool get hasItems => _operations.isNotEmpty;
  List<QueuedOperation> get pending => List.unmodifiable(_operations);
  static const _replaceOps = {'updateLot','addMortality','markFull','clearHangar','renameHangar','updateSetting','recordConsumption','addMoreFood'};

  void enqueue(Map<String,dynamic> rawOp) {
    final op   = rawOp['op']?.toString() ?? '';
    final data = Map<String,dynamic>.from(rawOp['data'] as Map? ?? rawOp);
    final id   = data['id']?.toString() ?? data['nom']?.toString() ?? '';
    if (id.isNotEmpty) {
      final idx = _operations.indexWhere((o) => o.op==op && (o.data['id']==id||o.data['nom']==id));
      if (idx>=0) {
        if (_replaceOps.contains(op)) _operations[idx] = QueuedOperation(id:_operations[idx].id,op:op,data:data,queuedAt:_operations[idx].queuedAt,retryCount:_operations[idx].retryCount);
        return;
      }
    }
    _operations.add(QueuedOperation(id:DateTime.now().millisecondsSinceEpoch.toString(),op:op,data:data,queuedAt:DateTime.now()));
    debugPrint('[SyncQueue] enqueued: \$op (\${_operations.length} pending)');
  }
  void dequeue(String id)       => _operations.removeWhere((o)=>o.id==id);
  void incrementRetry(String id){ final i=_operations.indexWhere((o)=>o.id==id); if(i>=0)_operations[i].retryCount++; }
  void dropFailed({int maxRetries=5}) => _operations.removeWhere((o)=>o.retryCount>=maxRetries);
  String toJson() => jsonEncode(_operations.map((o)=>o.toMap()).toList());
  void loadFromJson(String json){ try{ final l=jsonDecode(json) as List; _operations.clear(); _operations.addAll(l.map((m)=>QueuedOperation.fromMap(Map<String,dynamic>.from(m)))); }catch(e){debugPrint('[SyncQueue] error: \$e');} }
  void clear() => _operations.clear();
}
