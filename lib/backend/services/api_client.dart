import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'dart:typed_data';

class ApiClient {
  // Base API URL https://teal-moose-685827.hostingersite.com/public/api     http://10.0.2.2:8000/api  
  static const String baseUrl =
      "https://teal-moose-685827.hostingersite.com/public/api";

  // Token storage
  static String? _token;

  static void setToken(String token) {
    _token = token;
  }

  static void clearToken() {
    _token = null;
  }
  

  // Headers
 Future<Map<String, String>> _getHeaders({
  bool requireAuth = false,
}) async {
  return {
    'Content-Type': 'application/json',
    'Accept': 'application/json',

    if (requireAuth && _token != null)
      'Authorization': 'Bearer $_token',
  };
}
  // GET Request
Future<dynamic> get(
  String endpoint, {
  bool requireAuth = false,
}) async {
  final url = Uri.parse('$baseUrl/$endpoint');

  final headers = await _getHeaders(
    requireAuth: requireAuth,
    
  );

  try {
    // print("URL: $url");
    debugPrint("Request Headers: $headers");

    final response = await http.get(
      url,
      headers: headers,
      
    );

    // print("Status Code: ${response.statusCode}");
    // print("Response Headers: ${response.headers}");
    // print("Response Body: ${response.body}");

    return _processResponse(response);
  } catch (e) {
    throw Exception(
      "Network connectivity failed: $e",
    );
  }
}


Future<Uint8List> downloadBytes(
  String endpoint, {
  bool requireAuth = true,
}) async {
  final url = Uri.parse('$baseUrl/$endpoint');

  final headers = await _getHeaders(
    requireAuth: requireAuth,
  );

  headers['Accept'] = 'application/pdf';

  final response = await http.get(
    url,
    headers: headers,
  );

  if (response.statusCode < 200 ||
      response.statusCode >= 300) {
    throw Exception(
      'Receipt download failed: HTTP ${response.statusCode}',
    );
  }

  if (response.bodyBytes.isEmpty) {
    throw Exception('Receipt file is empty.');
  }

  return response.bodyBytes;
}

  // POST Request
  Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> body, {
    bool requireAuth = false,
  }) async {
    final url = Uri.parse('$baseUrl/$endpoint');

    try {
      final response = await http.post(
        url,
        headers: await _getHeaders(
          requireAuth: requireAuth,

        ),
        body: jsonEncode(body),
      );
    
      return _processResponse(response);
    } on HttpException {
        rethrow;
      } on SocketException catch (e) {
        throw Exception(
          'Network connection failed: $e',
        );
      } catch (e) {
        rethrow;
      }
  }

  // PUT Request
  Future<dynamic> put(
    String endpoint,
    Map<String, dynamic> body, {
    bool requireAuth = false,
  }) async {
    final url = Uri.parse('$baseUrl/$endpoint');

    try {
      final response = await http.put(
        url,
        headers: await _getHeaders(
          requireAuth: requireAuth,
        ),
        body: jsonEncode(body),
      );

      return _processResponse(response);
    } catch (e) {
      throw Exception(
        "Network request failed: $e",
      );
    }
  }

  // DELETE Request
 Future<dynamic> delete(
  String endpoint,
  Map<String, dynamic> body, {
  bool requireAuth = false,
}) async {
  final url = Uri.parse('$baseUrl/$endpoint');

  try {
    final response = await http.delete(
      url,
      headers: await _getHeaders(
        requireAuth: requireAuth,
      ),
      body: jsonEncode(body),
    );

    return _processResponse(response);
  } catch (e) {
    throw Exception(
      "Network request failed: $e",
    );
  }
}

  Future<dynamic> multipartPost(
  String endpoint,
  Map<String, String> fields,
  File? image, {
  bool requireAuth = false,
}) async {

  final request = http.MultipartRequest(
    'POST',
    Uri.parse('$baseUrl/$endpoint'),
  );

  request.headers.addAll(
    await _getHeaders(
      requireAuth: requireAuth,
    ),
  );

  request.fields.addAll(fields);

  if (image != null) {
    request.files.add(
      await http.MultipartFile.fromPath(
        'avatar',
        image.path,
      ),
    );
  }

  final streamed = await request.send();

  final response =
      await http.Response.fromStream(streamed);

  return _processResponse(response);
}

  // Handle Response
  
  // Handle Response
  dynamic _processResponse(http.Response response) {
    debugPrint('========== API RESPONSE ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint('Raw Body: ${response.body}');
    debugPrint('=================================');

    if (response.body.isEmpty) {
      throw Exception("Empty response");
    }

    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        "Server returned HTML instead of JSON:\n${response.body}",
      );
    }

    // Return the decoded JSON for success AND error responses.
    // This allows login to handle verification_step and user ID.
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    throw Exception("Invalid API response format");
  }

}
