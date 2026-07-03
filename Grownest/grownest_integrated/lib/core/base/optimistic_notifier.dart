import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../errors/failure.dart';
import '../utils/logger.dart';
// re-export AsyncUiState حتى تستطيع الـ Notifiers استيراده من هنا
// بدلاً من base_notifier القديم
export 'base_notifier.dart' show AsyncUiState;



sealed class OptimisticResult {
  const OptimisticResult();
}

final class OptimisticSuccess extends OptimisticResult {
  const OptimisticSuccess();
}

final class OptimisticFailure extends OptimisticResult {
  final Failure failure;
  const OptimisticFailure(this.failure);
}



abstract class BaseOptimisticNotifier<S> extends Notifier<S> {

  final Set<String> _activeOps = {};

  bool isOpActive(String tag) => _activeOps.contains(tag);



  Future<OptimisticResult> optimisticUpdate({
    required String tag,
    required void Function() optimistic,
    required Future<void> Function() persist,
    required void Function(S previous) rollback,
    bool guarded = true,
  }) async {
    if (guarded && _activeOps.contains(tag)) {
      AppLogger.debug('Skipped (already active): $tag');
      return const OptimisticFailure(
        ValidationFailure('Opération déjà en cours'),
      );
    }

    if (guarded) _activeOps.add(tag);


    final S previous = state;

    try {
  
      try {
        optimistic();
        AppLogger.debug('Optimistic applied: $tag');
      } catch (e, stack) {
        AppLogger.error('optimistic() threw in $tag', e, stack);
       
        return OptimisticFailure(UnknownFailure(e.toString()));
      }

  
      await persist();
      AppLogger.debug('Persisted: $tag');

      return const OptimisticSuccess();

    } on Failure catch (f, stack) {
      AppLogger.error('Known failure in $tag', f, stack);
      _safeRollback(tag, previous, rollback);
      return OptimisticFailure(f);

    } catch (e, stack) {
      AppLogger.error('Unexpected error in $tag', e, stack);
      _safeRollback(tag, previous, rollback);
      return OptimisticFailure(UnknownFailure(e.toString()));

    } finally {
      if (guarded) _activeOps.remove(tag);
    }
  }



  Future<OptimisticResult> safeLoad({
    required String tag,
    required Future<void> Function() load,
    required void Function() onDone,
    void Function(Failure failure)? onFail,
  }) async {
    AppLogger.debug('Loading: $tag');
    try {
      await load();
      onDone();
      AppLogger.debug('Loaded: $tag');
      return const OptimisticSuccess();

    } on Failure catch (f, stack) {
      AppLogger.error('Load failure in $tag', f, stack);
      onFail?.call(f);
      return OptimisticFailure(f);

    } catch (e, stack) {
      AppLogger.error('Load error in $tag', e, stack);
      final failure = UnknownFailure(e.toString());
      onFail?.call(failure);
      return OptimisticFailure(failure);
    }
  }

  Future<OptimisticResult> safePersist({
    required String tag,
    required Future<void> Function() persist,
  }) async {
    try {
      await persist();
      AppLogger.debug('Saved: $tag');
      return const OptimisticSuccess();

    } on Failure catch (f, stack) {
      AppLogger.error('Persist failure in $tag', f, stack);
      return OptimisticFailure(f);

    } catch (e, stack) {
      AppLogger.error('Persist error in $tag', e, stack);
      return OptimisticFailure(UnknownFailure(e.toString()));
    }
  }


  void _safeRollback(
    String tag,
    S previous,
    void Function(S previous) rollback,
  ) {
    try {
      rollback(previous);
      AppLogger.debug('Rolled back: $tag');
    } catch (e, stack) {
      AppLogger.error(
        'ROLLBACK FAILED in $tag — state may be inconsistent',
        e,
        stack,
      );
    }
  }

  void clearActiveOperations() {
    _activeOps.clear();

  }
}
