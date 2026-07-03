class RetryPolicy {
  final int maxRetries;
  final Duration delay;

  const RetryPolicy({
    this.maxRetries = 3,
    this.delay = const Duration(seconds: 2),
  });

  Future<T> execute<T>(Future<T> Function() action) async {
    int attempt = 0;
    while (true) {
      try {
        return await action();
      } catch (e) {
        attempt++;
        if (attempt >= maxRetries) rethrow;
        await Future.delayed(delay * attempt);
      }
    }
  }
}
