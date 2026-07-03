class CachePolicy {
  final Duration maxAge;
  final bool forceRefresh;

  const CachePolicy({
    this.maxAge = const Duration(minutes: 15),
    this.forceRefresh = false,
  });

  bool isExpired(DateTime? lastFetched) {
    if (forceRefresh || lastFetched == null) return true;
    return DateTime.now().difference(lastFetched) > maxAge;
  }
}
