import 'dart:convert';

import 'package:http/http.dart'
    as http;

import '../config/api_config.dart';
import '../config/app_constants.dart';
import '../models/user.dart';

class AdminException
    implements Exception {
  final String message;

  final int? statusCode;

  const AdminException(
    this.message, {
    this.statusCode,
  });

  @override
  String toString() {
    return message;
  }
}

class AdminService {
  final http.Client _client;

  AdminService({
    http.Client? client,
  }) : _client =
            client ?? http.Client();

  Future<List<AppUser>>
      getUsers() async {
    final uri =
        Uri.parse(
      ApiConfig.users,
    ).replace(
      queryParameters: {
        'limit': '0',
      },
    );

    final data =
        await _getJson(
      uri,
    );

    final rawUsers =
        data['users'];

    if (rawUsers is! List) {
      throw const AdminException(
        'Invalid user response.',
      );
    }

    return rawUsers
        .whereType<Map>()
        .map(
          (item) =>
              AppUser.fromJson(
            Map<String, dynamic>.from(
              item,
            ),
          ),
        )
        .toList();
  }

  Future<Map<String, dynamic>>
      addProduct(
    Map<String, dynamic> data,
  ) {
    return _sendJson(
      method: 'POST',
      uri: Uri.parse(
        '${ApiConfig.products}/add',
      ),
      body: data,
    );
  }

  Future<Map<String, dynamic>>
      updateProduct(
    int productId,
    Map<String, dynamic> data,
  ) {
    return _sendJson(
      method: 'PATCH',
      uri: Uri.parse(
        ApiConfig.productById(
          productId,
        ),
      ),
      body: data,
    );
  }

  Future<Map<String, dynamic>>
      deleteProduct(
    int productId,
  ) {
    return _sendJson(
      method: 'DELETE',
      uri: Uri.parse(
        ApiConfig.productById(
          productId,
        ),
      ),
    );
  }

  Future<Map<String, dynamic>>
      updateUserRole(
    int userId,
    String role,
  ) {
    return _sendJson(
      method: 'PATCH',
      uri: Uri.parse(
        '${ApiConfig.users}/$userId',
      ),
      body: {
        'role': role,
      },
    );
  }

  Future<Map<String, dynamic>>
      deleteUser(
    int userId,
  ) {
    return _sendJson(
      method: 'DELETE',
      uri: Uri.parse(
        '${ApiConfig.users}/$userId',
      ),
    );
  }

  Future<Map<String, dynamic>>
      _getJson(
    Uri uri,
  ) async {
    final response =
        await _client
            .get(
              uri,
              headers:
                  _headers,
            )
            .timeout(
              const Duration(
                seconds:
                    AppConstants
                        .apiTimeoutSeconds,
              ),
            );

    return _decode(
      response,
    );
  }

  Future<Map<String, dynamic>>
      _sendJson({
    required String method,
    required Uri uri,
    Map<String, dynamic>? body,
  }) async {
    late http.Response response;

    final encodedBody =
        body == null
            ? null
            : jsonEncode(
                body,
              );

    switch (method) {
      case 'POST':
        response =
            await _client
                .post(
                  uri,
                  headers:
                      _headers,
                  body:
                      encodedBody,
                )
                .timeout(
                  const Duration(
                    seconds:
                        AppConstants
                            .apiTimeoutSeconds,
                  ),
                );
        break;

      case 'PATCH':
        response =
            await _client
                .patch(
                  uri,
                  headers:
                      _headers,
                  body:
                      encodedBody,
                )
                .timeout(
                  const Duration(
                    seconds:
                        AppConstants
                            .apiTimeoutSeconds,
                  ),
                );
        break;

      case 'DELETE':
        response =
            await _client
                .delete(
                  uri,
                  headers:
                      _headers,
                )
                .timeout(
                  const Duration(
                    seconds:
                        AppConstants
                            .apiTimeoutSeconds,
                  ),
                );
        break;

      default:
        throw AdminException(
          'Unsupported request: '
          '$method',
        );
    }

    return _decode(
      response,
    );
  }

  Map<String, dynamic> _decode(
    http.Response response,
  ) {
    dynamic decoded;

    try {
      decoded =
          response.body.isEmpty
              ? <String, dynamic>{}
              : jsonDecode(
                  response.body,
                );
    } catch (_) {
      decoded =
          <String, dynamic>{};
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      String message =
          'Admin request failed.';

      if (decoded is Map) {
        message =
            decoded['message']
                    ?.toString() ??
                decoded['error']
                    ?.toString() ??
                message;
      }

      throw AdminException(
        message,
        statusCode:
            response.statusCode,
      );
    }

    if (decoded is! Map) {
      throw const AdminException(
        'Invalid admin response.',
      );
    }

    return Map<String, dynamic>.from(
      decoded,
    );
  }

  Map<String, String>
      get _headers {
    return const {
      'Content-Type':
          'application/json',
      'Accept':
          'application/json',
    };
  }

  void dispose() {
    _client.close();
  }
}