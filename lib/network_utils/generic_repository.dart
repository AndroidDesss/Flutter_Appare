import 'dart:io';
import 'common_api_response.dart';
import 'network_api_service.dart';

class GenericRepository {
  final NetworkApiService _apiService = NetworkApiService();

  Future<CommonApiResponse<T>> getData<T>(
    String url, {
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    final response = await _apiService.getRequest(url);
    return CommonApiResponse.fromJson(response, fromJson);
  }

  Future<CommonApiResponse<T>> postForm<T>(
    String url,
    Map<String, String> body, {
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    final response = await _apiService.postForm(url, body);
    return CommonApiResponse.fromJson(response, fromJson);
  }

  Future<CommonApiResponse<T>> postMultipart<T>(
    String url,
    Map<String, String> fields, {
    File? imageFile,
    String imageFieldName = 'image',
    String method = 'POST',
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    final response = await _apiService.postMultipart(
      url,
      fields,
      imageFile: imageFile,
      imageFieldName: imageFieldName,
      method: method,
    );
    return CommonApiResponse.fromJson(response, fromJson);
  }

  /// Identity mapper for mutation calls that don't parse into an entity.
  static Map<String, dynamic> asMap(Map<String, dynamic> json) => json;
}
