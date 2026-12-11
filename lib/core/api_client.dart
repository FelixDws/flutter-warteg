import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Alamat backend (api-warteg).
///
/// Bisa diganti saat menjalankan aplikasi tanpa mengubah kode:
///   flutter run --dart-define=API_URL=http://192.168.1.10:8080
/// atau URL hosting: --dart-define=API_URL=https://api-warteg.example.com
class ApiConfig {
  static const _fromEnv = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_fromEnv.isNotEmpty) return _fromEnv;
    // Emulator Android melihat komputer host lewat 10.0.2.2, bukan localhost.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }
}

/// Error dari server/jaringan dengan pesan yang siap ditampilkan ke pengguna.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Klien HTTP tipis. Semua response backend berbentuk `{"data": ...}` untuk
/// sukses dan `{"error": {"message": ..., "code": ...}}` untuk gagal.
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  /// JWT dari login; dipasang otomatis sebagai header Authorization.
  String? token;

  final http.Client _http = http.Client();

  Future<dynamic> get(String path, {Duration? timeout}) =>
      _send('GET', path, timeout: timeout);

  Future<dynamic> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<dynamic> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Duration? timeout,
  }) async {
    final request = http.Request(method, Uri.parse('${ApiConfig.baseUrl}$path'))
      ..headers['Accept'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response res;
    try {
      res = await (() async {
        final streamed = await _http.send(request);
        return http.Response.fromStream(streamed);
      })()
          // Server Neon gratis bisa butuh beberapa detik untuk "bangun".
          .timeout(timeout ?? const Duration(seconds: 25));
    } on TimeoutException {
      throw const ApiException('Server tidak merespons. Coba lagi sebentar.');
    } catch (_) {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi dan alamat API.',
      );
    }

    dynamic decoded;
    if (res.bodyBytes.isNotEmpty) {
      try {
        decoded = jsonDecode(utf8.decode(res.bodyBytes, allowMalformed: true));
      } catch (_) {
        // bukan JSON (mis. halaman error dari proxy) -> ditangani di bawah
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return decoded is Map ? decoded['data'] : null;
    }

    String? message;
    if (decoded is Map && decoded['error'] is Map) {
      message = decoded['error']['message'] as String?;
    }
    if (res.statusCode == 401 && !path.startsWith('/api/auth/')) {
      message = 'Sesi berakhir. Silakan keluar lalu masuk lagi.';
    }
    throw ApiException(
      message ?? 'Terjadi kesalahan di server (${res.statusCode})',
      statusCode: res.statusCode,
    );
  }
}
