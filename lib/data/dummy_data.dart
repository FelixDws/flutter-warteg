/// Akun & menu bawaan sekarang ada di database (lihat api-warteg/prisma/seed.js).
/// Di aplikasi tinggal daftar kategori.
class DummyData {
  static const categories = ['Semua', 'Nasi', 'Lauk', 'Sayur', 'Minuman'];

  /// Daftar kategori yang boleh dipilih admin saat input menu.
  static List<String> get inputCategories =>
      categories.where((c) => c != 'Semua').toList();
}
