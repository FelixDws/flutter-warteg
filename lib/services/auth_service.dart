import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_client.dart';
import '../models/user.dart';
import 'menu_service.dart';

/// Auth lewat backend (api-warteg + Neon). Akun disimpan di database online;
/// di perangkat hanya disimpan token login (JWT) di shared_preferences supaya
/// pengguna tidak perlu masuk ulang tiap membuka aplikasi.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _tokenKey = 'warteg_token';

  late SharedPreferences _prefs;
  AppUser? currentUser;

  bool get isLoggedIn => currentUser != null;

  /// Cepat & tanpa jaringan: hanya membaca token tersimpan.
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    ApiClient.instance.token = _prefs.getString(_tokenKey);
  }

  /// Memvalidasi token tersimpan ke server dan memuat profil. Dipanggil dari
  /// splash screen supaya layar tidak kosong saat menunggu jaringan.
  Future<void> restoreSession() async {
    if (ApiClient.instance.token == null) return;
    try {
      final data = await ApiClient.instance
          .get('/api/profile', timeout: const Duration(seconds: 12));
      currentUser = AppUser.fromJson(data as Map<String, dynamic>);
    } on ApiException catch (e) {
      // Token kedaluwarsa/tidak valid, atau akunnya sudah dihapus: buang token.
      // Kalau hanya jaringan yang bermasalah, token dibiarkan; pengguna
      // diarahkan ke layar login dan bisa mencoba lagi.
      if (e.statusCode == 401 || e.statusCode == 404) await _clearSession();
    } catch (_) {
      // respons tak terduga: anggap belum login
    }
  }

  /// Mengembalikan pesan error, atau `null` jika berhasil.
  Future<String?> login(String email, String password) async {
    try {
      final data = await ApiClient.instance.post('/api/auth/login', body: {
        'email': email.trim(),
        'password': password,
      }) as Map<String, dynamic>;

      final token = data['token'] as String;
      ApiClient.instance.token = token;
      await _prefs.setString(_tokenKey, token);
      currentUser = AppUser.fromJson(data['user'] as Map<String, dynamic>);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Respons server tidak dikenali';
    }
  }

  /// Mengembalikan pesan error, atau `null` jika berhasil.
  Future<String?> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    try {
      await ApiClient.instance.post('/api/auth/register', body: {
        'name': name.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
        'password': password,
      });
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Respons server tidak dikenali';
    }
  }

  Future<void> logout() async {
    await _clearSession();
    MenuService.instance.clear();
  }

  Future<void> _clearSession() async {
    currentUser = null;
    ApiClient.instance.token = null;
    await _prefs.remove(_tokenKey);
  }
}
