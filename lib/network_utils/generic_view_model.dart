import 'package:flutter/material.dart';
import 'error_exception.dart';

/// Base class for all feature view-models. Provides shared loading state and a
/// generic API-call wrapper that centralises error propagation and notifying.
abstract class GenericViewModel extends ChangeNotifier {
  bool _loading = false;
  bool get loading => _loading;

  void setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  /// Runs [apiCall], toggling [loading] and forwarding the result to
  /// [onSuccess]. Typed [ApiException]s are rethrown for the caller to handle.
  Future<T?> handleApiCall<T>(
    Future<T> Function() apiCall, {
    void Function(T response)? onSuccess,
    bool showLoader = true,
  }) async {
    if (showLoader) setLoading(true);
    try {
      final response = await apiCall();
      onSuccess?.call(response);
      return response;
    } on ApiException {
      rethrow;
    } catch (_) {
      rethrow;
    } finally {
      if (showLoader) setLoading(false);
    }
  }
}
