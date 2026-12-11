import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../models/menu_item.dart';

/// Daftar menu dari backend (tabel `menus` di Neon). Data dimuat lewat
/// [refresh] setelah login; tambah/ubah/hapus hanya berhasil untuk akun admin
/// (server yang memeriksa) dan melempar [ApiException] bila gagal.
class MenuService extends ChangeNotifier {
  MenuService._();
  static final MenuService instance = MenuService._();

  List<MenuItem> _items = [];
  bool _loading = false;
  String? _error;

  List<MenuItem> get items => List.unmodifiable(_items);
  bool get loading => _loading;

  /// Pesan error dari [refresh] terakhir, atau `null` jika berhasil.
  String? get error => _error;

  /// Ambil ulang seluruh menu dari server. Tidak melempar error; hasilnya
  /// dibaca lewat [error].
  Future<void> refresh() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await ApiClient.instance.get('/api/menus') as List;
      _items = data
          .map((e) => MenuItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Data menu dari server tidak dapat dibaca';
    }
    _loading = false;
    notifyListeners();
  }

  /// Kosongkan data lokal (dipanggil saat logout).
  void clear() {
    _items = [];
    _error = null;
    _loading = false;
    notifyListeners();
  }

  MenuItem? byId(String id) {
    for (final m in _items) {
      if (m.id == id) return m;
    }
    return null;
  }

  Future<void> add(MenuItem item) async {
    final data =
        await ApiClient.instance.post('/api/menus', body: item.toApiJson());
    _items.insert(0, MenuItem.fromJson(data as Map<String, dynamic>));
    notifyListeners();
  }

  Future<void> update(MenuItem item) async {
    final data = await ApiClient.instance
        .put('/api/menus/${item.id}', body: item.toApiJson());
    final saved = MenuItem.fromJson(data as Map<String, dynamic>);
    final i = _items.indexWhere((m) => m.id == saved.id);
    if (i == -1) {
      _items.insert(0, saved);
    } else {
      _items[i] = saved;
    }
    notifyListeners();
  }

  Future<void> remove(String id) async {
    await ApiClient.instance.delete('/api/menus/$id');
    _items.removeWhere((m) => m.id == id);
    notifyListeners();
  }

  /// Kembalikan ke menu bawaan (berlaku untuk semua pengguna).
  Future<void> resetToDummy() async {
    final data = await ApiClient.instance.post('/api/menus/reset') as List;
    _items = data
        .map((e) => MenuItem.fromJson(e as Map<String, dynamic>))
        .toList();
    notifyListeners();
  }
}
