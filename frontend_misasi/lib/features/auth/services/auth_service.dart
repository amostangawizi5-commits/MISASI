import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_models.dart';

class AuthApiException implements Exception {
  const AuthApiException(this.message, this.statusCode);

  final String message;
  final int statusCode;

  @override
  String toString() => message;
}

class LeadershipRole {
  const LeadershipRole({required this.code, required this.name});

  final String code;
  final String name;

  factory LeadershipRole.fromJson(Map<String, dynamic> json) => LeadershipRole(
    code: json['code'] as String,
    name: json['name'] as String,
  );
}

class RegistrationResult {
  const RegistrationResult({required this.phone, this.devOtp});

  final String phone;
  final String? devOtp;

  factory RegistrationResult.fromJson(Map<String, dynamic> json) =>
      RegistrationResult(
        phone: json['phone'] as String,
        devOtp: json['devOtp'] as String?,
      );
}

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.roles,
    required this.userId,
    required this.name,
    this.phone,
  });

  final String accessToken;
  final String refreshToken;
  final List<String> roles;
  final String userId;
  final String name;
  final String? phone;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final user = (json['user'] as Map?)?.cast<String, dynamic>();
    return AuthSession(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      roles: (json['roles'] as List? ?? const []).cast<String>(),
      userId: user?['id'] as String? ?? '',
      name: user?['name'] as String? ?? 'MG2021 Member',
      phone: user?['phone'] as String?,
    );
  }
}

AuthUser authUserFromSession(AuthSession session) => AuthUser(
  id: session.userId,
  name: session.name,
  role: roleFromBackendCodes(session.roles),
  phone: session.phone,
  accessToken: session.accessToken,
  refreshToken: session.refreshToken,
);

class AuthService {
  AuthService({http.Client? client, this._baseUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String? _baseUrl;

  static const _sessionKey = 'misasi_auth_session';

  Future<void> saveSession(AuthSession session) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        _sessionKey,
        jsonEncode({
          'accessToken': session.accessToken,
          'refreshToken': session.refreshToken,
          'roles': session.roles,
          'user': {
            'id': session.userId,
            'name': session.name,
            'phone': session.phone,
          },
        }),
      );
    } catch (error) {
      debugPrint('Session could not be saved: $error');
    }
  }

  Future<AuthSession?> loadSession() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(_sessionKey);
      if (raw == null || raw.isEmpty) return null;
      try {
        return AuthSession.fromJson(
          (jsonDecode(raw) as Map).cast<String, dynamic>(),
        );
      } catch (_) {
        await preferences.remove(_sessionKey);
      }
    } catch (error) {
      debugPrint('Session could not be loaded: $error');
      return null;
    }
    return null;
  }

  Future<void> clearSession() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(_sessionKey);
    } catch (error) {
      debugPrint('Session could not be cleared: $error');
    }
  }

  String get baseUrl {
    const configured = String.fromEnvironment('API_BASE_URL');
    final override = _baseUrl;
    if (override != null && override.isNotEmpty) return override;
    if (configured.isNotEmpty) return configured;
    return kIsWeb
        ? 'http://localhost:4000/api/v1'
        : 'http://192.168.173.219:4000/api/v1';
  }

  Future<List<LeadershipRole>> fetchLeadershipRoles() async {
    final response = await _client.get(
      Uri.parse('$baseUrl/auth/leadership-roles'),
    );
    final json = _decode(response);
    return (json['roles'] as List? ?? const [])
        .map(
          (item) =>
              LeadershipRole.fromJson((item as Map).cast<String, dynamic>()),
        )
        .toList();
  }

  Future<RegistrationResult> register({
    required String fullName,
    required String phone,
    required String password,
    required String roleCode,
  }) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'fullName': fullName,
        'phone': phone,
        'password': password,
        'roleCode': roleCode,
      }),
    );
    return RegistrationResult.fromJson(_decode(response));
  }

  Future<void> verifyOtp({required String phone, required String code}) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/auth/verify-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone': phone, 'code': code, 'purpose': 'REGISTER'}),
    );
    _decode(response);
  }

  Future<AuthSession> login({
    required String phoneOrUsername,
    required String password,
  }) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'phoneOrUsername': phoneOrUsername,
        'password': password,
      }),
    );
    return AuthSession.fromJson(_decode(response));
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> body;
    try {
      body = (jsonDecode(response.body) as Map).cast<String, dynamic>();
    } catch (_) {
      body = <String, dynamic>{};
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthApiException(
        body['message'] as String? ?? 'Server request failed',
        response.statusCode,
      );
    }
    return body;
  }
}
