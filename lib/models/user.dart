/// Pengguna dari backend (tabel `users` di Neon). Password tidak pernah
/// dikirim ke aplikasi.
class AppUser {
  final int id;
  final String name;
  final String email;
  final String phone;

  /// 'admin' atau 'user'
  final String role;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.role = 'user',
  });

  bool get isAdmin => role == 'admin';

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String,
        email: json['email'] as String,
        phone: (json['phone'] as String?) ?? '',
        role: (json['role'] as String?) ?? 'user',
      );
}
