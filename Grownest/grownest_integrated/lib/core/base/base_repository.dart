import '../errors/failure.dart';
import '../utils/logger.dart';

/// Helper mixin for all repository implementations.
/// Wraps any operation and converts exceptions → Failure.
mixin RepositoryMixin {
  Future<T> safeCall<T>(Future<T> Function() action,
      {String? context}) async {
    try {
      return await action();
    } catch (e, stack) {
      AppLogger.error('Repository error${context != null ? ' [$context]' : ''}',
          e, stack);
      throw CacheFailure(e.toString());
    }
  }
}
