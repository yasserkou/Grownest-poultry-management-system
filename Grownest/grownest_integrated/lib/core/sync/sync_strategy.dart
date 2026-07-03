enum SyncStrategy {
  /// Always use local data — never fetch remote
  localOnly,

  /// Always fetch remote if available
  remoteFirst,

  /// Use local, refresh in background
  localThenRemote,
}
