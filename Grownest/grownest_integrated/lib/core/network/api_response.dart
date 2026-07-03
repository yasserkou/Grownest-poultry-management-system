class ApiResponse<T> {
  final T? data;
  final String? error;
  final bool success;

  const ApiResponse({this.data, this.error, required this.success});

  const ApiResponse.success(T data)
      : data = data,
        error = null,
        success = true;

  const ApiResponse.failure(String message)
      : data = null,
        error = message,
        success = false;
}
