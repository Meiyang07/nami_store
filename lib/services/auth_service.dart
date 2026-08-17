import '../config/api_config.dart';
import '../models/user.dart';
import 'api_service.dart';

class AuthSession {
  final AppUser user;
  final String accessToken;
  final String refreshToken;

  const AuthSession({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });
}

class AuthTokens {
  final String accessToken;
  final String refreshToken;

  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
  });
}

class AuthService {
  final ApiService _apiService;

  AuthService(
    this._apiService,
  );

  Future<AuthSession> login({
    required String identifier,
    required String password,
  }) async {
    final username =
        await _resolveUsername(
      identifier.trim(),
    );

    final response =
        await _apiService.post(
      ApiConfig.login,
      body: {
        'username': username,
        'password': password,
        'expiresInMins': 60,
      },
    );

    if (response is! Map) {
      throw const ApiException(
        'Invalid login response.',
      );
    }

    final data =
        Map<String, dynamic>.from(
      response,
    );

    final accessToken =
        data['accessToken']
                ?.toString() ??
            '';

    final refreshToken =
        data['refreshToken']
                ?.toString() ??
            '';

    if (accessToken.isEmpty) {
      throw const ApiException(
        'Login succeeded but no '
        'access token was returned.',
      );
    }

    var user = AppUser.fromJson(
      data,
    );

    try {
      user = await getCurrentUser(
        accessToken,
      );
    } catch (_) {
      // The login response already
      // contains basic user information,
      // so use it as a fallback.
    }

    return AuthSession(
      user: user,
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  Future<AppUser> getCurrentUser(
    String accessToken,
  ) async {
    final response =
        await _apiService.get(
      ApiConfig.currentUser,
      token: accessToken,
    );

    if (response is! Map) {
      throw const ApiException(
        'Invalid user response.',
      );
    }

    return AppUser.fromJson(
      Map<String, dynamic>.from(
        response,
      ),
    );
  }

  Future<AuthTokens> refreshSession(
    String refreshToken,
  ) async {
    final response =
        await _apiService.post(
      ApiConfig.refreshToken,
      body: {
        'refreshToken':
            refreshToken,
        'expiresInMins': 60,
      },
    );

    if (response is! Map) {
      throw const ApiException(
        'Invalid token refresh response.',
      );
    }

    final data =
        Map<String, dynamic>.from(
      response,
    );

    final newAccessToken =
        data['accessToken']
                ?.toString() ??
            '';

    final newRefreshToken =
        data['refreshToken']
                ?.toString() ??
            '';

    if (newAccessToken.isEmpty) {
      throw const ApiException(
        'Could not refresh session.',
      );
    }

    return AuthTokens(
      accessToken: newAccessToken,
      refreshToken:
          newRefreshToken.isEmpty
              ? refreshToken
              : newRefreshToken,
    );
  }

  Future<AppUser> register({
    required String firstName,
    required String lastName,
    required String email,
    required String username,
    required String password,
    String phone = '',
  }) async {
    final response =
        await _apiService.post(
      '${ApiConfig.users}/add',
      body: {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'username': username,
        'password': password,
        'phone': phone,
      },
    );

    if (response is! Map) {
      throw const ApiException(
        'Invalid registration response.',
      );
    }

    return AppUser.fromJson(
      Map<String, dynamic>.from(
        response,
      ),
    );
  }

  Future<String> _resolveUsername(
    String identifier,
  ) async {
    if (!identifier.contains('@')) {
      return identifier;
    }

    final uri = Uri.parse(
      '${ApiConfig.users}/search',
    ).replace(
      queryParameters: {
        'q': identifier,
      },
    );

    final response =
        await _apiService.get(
      uri.toString(),
    );

    if (response is! Map) {
      throw const ApiException(
        'Could not find an account '
        'with that email address.',
      );
    }

    final users = response['users'];

    if (users is! List) {
      throw const ApiException(
        'Could not find an account '
        'with that email address.',
      );
    }

    for (final item in users) {
      if (item is! Map) {
        continue;
      }

      final user =
          Map<String, dynamic>.from(
        item,
      );

      final email =
          user['email']
              ?.toString()
              .toLowerCase();

      if (email ==
          identifier.toLowerCase()) {
        final username =
            user['username']
                    ?.toString() ??
                '';

        if (username.isNotEmpty) {
          return username;
        }
      }
    }

    throw const ApiException(
      'No account was found '
      'with that email address.',
    );
  }
}