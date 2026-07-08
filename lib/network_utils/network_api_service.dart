import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

/// Low-level HTTP client for the Smart Inventory API.
///
/// Supports form POST, GET and multipart (image) upload. Every request and
/// response is printed in a boxed format via [log] for easy debugging.
class NetworkApiService {
  static const Duration _timeout = Duration(seconds: 30);
  // Image uploads can be large, so allow more time than plain requests.
  static const Duration _uploadTimeout = Duration(seconds: 90);

  /// GET request
  Future<Map<String, dynamic>> getRequest(String url) async {
    _logRequest('GET', url, null);
    try {
      final res = await http.get(Uri.parse(url)).timeout(_timeout);
      _logResponse(url, res.statusCode, res.body);
      return _parse(res.body);
    } catch (e) {
      _logError(url, e);
      return {'error': e.toString()};
    }
  }

  /// POST with form fields (no image)
  Future<Map<String, dynamic>> postForm(
    String url,
    Map<String, String> body,
  ) async {
    _logRequest('POST', url, body);
    try {
      final res = await http.post(Uri.parse(url), body: body).timeout(_timeout);
      _logResponse(url, res.statusCode, res.body);
      return _parse(res.body);
    } catch (e) {
      _logError(url, e);
      return {'error': e.toString()};
    }
  }

  /// Multipart POST with an optional jpeg image
  Future<Map<String, dynamic>> postMultipart(
    String url,
    Map<String, String> fields, {
    File? imageFile,
    String imageFieldName = 'image',
    String method = 'POST',
  }) async {
    _logRequest('$method (multipart)', url, {
      ...fields,
      if (imageFile != null) imageFieldName: imageFile.path,
    });
    try {
      final request = http.MultipartRequest(method, Uri.parse(url));
      request.fields.addAll(fields);

      if (imageFile != null) {
        final ext = imageFile.path.split('.').last.toLowerCase();
        final subtype = ext == 'png'
            ? 'png'
            : ext == 'webp'
                ? 'webp'
                : ext == 'heic' || ext == 'heif'
                    ? 'heic'
                    : 'jpeg';
        final imageName = '${DateTime.now().millisecondsSinceEpoch}.$ext';
        request.files.add(
          await http.MultipartFile.fromPath(
            imageFieldName,
            imageFile.path,
            filename: imageName,
            contentType: MediaType('image', subtype),
          ),
        );
      }

      final streamed = await request.send().timeout(_uploadTimeout);
      final res = await http.Response.fromStream(streamed);
      _logResponse(url, res.statusCode, res.body);
      return _parse(res.body);
    } catch (e) {
      _logError(url, e);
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

  // ---------------------------------------------------------------------------
  // Boxed request / response logging
  // ---------------------------------------------------------------------------
  static const String _top =
      '╔══════════════════ ServerResponse ══════════════════';
  static const String _bottom =
      '╚═════════════════════════════════════════════════════';

  void _logRequest(String method, String url, Object? body) {
    log('\n$_top\n'
        '║ REQUEST  : $method\n'
        '║ URL      : $url\n'
        '║ BODY     : ${body ?? '-'}\n'
        '$_bottom');
  }

  void _logResponse(String url, int statusCode, String body) {
    log('\n$_top\n'
        '║ RESPONSE : $url\n'
        '║ STATUS   : $statusCode\n'
        '║ BODY     : $body\n'
        '$_bottom');
  }

  void _logError(String url, Object error) {
    log('\n$_top\n'
        '║ ERROR    : $url\n'
        '║ MESSAGE  : $error\n'
        '$_bottom');
  }
}
