enum UiState { loading, success, error, idle }

class UiResult<T> {
  final T? data;
  String message;
  UiState state;

  UiResult({required this.state, this.message = "", this.data});

  bool get hasError => state == UiState.error;
}
