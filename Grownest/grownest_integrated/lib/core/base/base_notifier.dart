import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../errors/failure.dart';

/// Generic state for all features.
class AsyncUiState<T> {
  final T? data;
  final bool isLoading;
  final Failure? failure;

  const AsyncUiState({
    this.data,
    this.isLoading = false,
    this.failure,
  });

  const AsyncUiState.initial()
      : data = null,
        isLoading = false,
        failure = null;

  const AsyncUiState.loading()
      : data = null,
        isLoading = true,
        failure = null;

  AsyncUiState<T> copyWith({
    T? data,
    bool? isLoading,
    Failure? failure,
    bool clearFailure = false,
  }) =>
      AsyncUiState<T>(
        data: data ?? this.data,
        isLoading: isLoading ?? this.isLoading,
        failure: clearFailure ? null : (failure ?? this.failure),
      );

  bool get hasData => data != null;
  bool get hasError => failure != null;
}

/// All Riverpod notifiers that hold a list extend this.
abstract class BaseListNotifier<T> extends Notifier<AsyncUiState<List<T>>> {
  @override
  AsyncUiState<List<T>> build() => const AsyncUiState.initial();

  void setLoading() => state = const AsyncUiState.loading();

  void setData(List<T> data) =>
      state = AsyncUiState(data: data, isLoading: false, failure: null);

  void setFailure(Failure failure) =>
      state = AsyncUiState(data: state.data, isLoading: false, failure: failure);
}
