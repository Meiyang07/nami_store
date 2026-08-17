import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic responseData;

  const ApiException(
    this.message, {
    this.statusCode,
    this.responseData,
  });

  bool get isUnauthorized {
    return statusCode == 401 || statusCode == 403;
  }

  @override
  String toString() {
    if (statusCode != null) {
      return 'ApiException($statusCode): $message';
    }

    return 'ApiException: $message';
  }
}

class ApiService {
  final http.Client _client;

  ApiService({
    http.Client? client,
  }) : _client = client ?? http.Client();

  Duration get _timeout {
    return const Duration(
      seconds: AppConstants.apiTimeoutSeconds,
    );
  }

  Future<dynamic> get(
    String url, {
    String? token,
    Map<String, String>? headers,
  }) async {
    return _performRequest(
      () {
        return _client.get(
          Uri.parse(url),
          headers: _buildHeaders(
            token: token,
            headers: headers,
          ),
        );
      },
    );
  }

  Future<dynamic> post(
    String url, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? headers,
  }) async {
    return _performRequest(
      () {
        return _client.post(
          Uri.parse(url),
          headers: _buildHeaders(
            token: token,
            headers: headers,
            includeContentType: true,
          ),
          body: body == null
              ? null
              : jsonEncode(body),
        );
      },
    );
  }

  Future<dynamic> put(
    String url, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? headers,
  }) async {
    return _performRequest(
      () {
        return _client.put(
          Uri.parse(url),
          headers: _buildHeaders(
            token: token,
            headers: headers,
            includeContentType: true,
          ),
          body: body == null
              ? null
              : jsonEncode(body),
        );
      },
    );
  }

  Future<dynamic> patch(
    String url, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? headers,
  }) async {
    return _performRequest(
      () {
        return _client.patch(
          Uri.parse(url),
          headers: _buildHeaders(
            token: token,
            headers: headers,
            includeContentType: true,
          ),
          body: body == null
              ? null
              : jsonEncode(body),
        );
      },
    );
  }

  Future<dynamic> delete(
    String url, {
    String? token,
    Map<String, String>? headers,
  }) async {
    return _performRequest(
      () {
        return _client.delete(
          Uri.parse(url),
          headers: _buildHeaders(
            token: token,
            headers: headers,
          ),
        );
      },
    );
  }

  Map<String, String> _buildHeaders({
    String? token,
    Map<String, String>? headers,
    bool includeContentType = false,
  }) {
    final result = <String, String>{
      'Accept': 'application/json',
    };

    if (includeContentType) {
      result['Content-Type'] =
          'application/json';
    }

    if (token != null &&
        token.trim().isNotEmpty) {
      result['Authorization'] =
          'Bearer $token';
    }

    if (headers != null) {
      result.addAll(headers);
    }

    return result;
  }

  Future<dynamic> _performRequest(
    Future<http.Response> Function() request,
  ) async {
    try {
      final response =
          await request().timeout(_timeout);

      return _processResponse(response);
    } on TimeoutException {
      throw const ApiException(
        'The request took too long. '
        'Please check your internet connection.',
      );
    } on http.ClientException catch (error) {
      throw ApiException(
        'Network error: ${error.message}',
      );
    } on ApiException {
      rethrow;
    } catch (error) {
      throw ApiException(
        'Unexpected error: $error',
      );
    }
  }

  dynamic _processResponse(
    http.Response response,
  ) {
    dynamic data;

    if (response.bodyBytes.isNotEmpty) {
      final bodyText = utf8.decode(
        response.bodyBytes,
      );

      try {
        data = jsonDecode(bodyText);
      } catch (_) {
        data = bodyText;
      }
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    throw ApiException(
      _extractErrorMessage(data),
      statusCode: response.statusCode,
      responseData: data,
    );
  }

  String _extractErrorMessage(
    dynamic data,
  ) {
    if (data is Map) {
      final message = data['message'];

      if (message != null) {
        return message.toString();
      }

      final error = data['error'];

      if (error != null) {
        return error.toString();
      }
    }

    if (data is String &&
        data.trim().isNotEmpty) {
      return data;
    }

    return 'Something went wrong while '
        'communicating with the server.';
  }

  void dispose() {
    _client.close();
  }
}