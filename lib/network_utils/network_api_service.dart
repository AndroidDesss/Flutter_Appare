import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class NetworkApiService {
  static const Duration _timeout = Duration(seconds: 30);

  /// GET request
  Future<Map<String, dynamic>> getRequest(String url) async {
    try {
      final res = await http.get(Uri.parse(url)).timeout(_timeout);
      return _parse(res.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  /// POST with form fields (no image)
  Future<Map<String, dynamic>> postForm(
    String url,
    Map<String, String> body,
  ) async {
    try {
      final res = await http.post(Uri.parse(url), body: body).timeout(_timeout);
      return _parse(res.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  /// Multipart POST with an optional jpeg image
  Future<Map<String, dynamic>> postMultipart(
    String url,
    Map<String, String> fields, {
    File? imageFile,
    String imageFieldName = 'image',
  }) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(url));
      request.fields.addAll(fields);

      if (imageFile != null) {
        final imageName = '${DateTime.now().millisecondsSinceEpoch}.jpeg';
        request.files.add(
          await http.MultipartFile.fromPath(
            imageFieldName,
            imageFile.path,
            filename: imageName,
            contentType: MediaType('image', 'jpeg'),
          ),
        );
      }

      final streamed = await request.send().timeout(_timeout);
      final res = await http.Response.fromStream(streamed);
      return _parse(res.body);
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  Map<String, dynamic> _parse(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
      return {'data': decoded};
    } catch (_) {
      return {'raw': body, 'error': 'parse_error'};
    }
  }
}
