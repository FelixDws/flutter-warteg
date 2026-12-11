class MenuItem {
  final String id;
  final String name;
  final String category; // Nasi, Lauk, Sayur, Minuman
  final int price;
  final String description;

  /// Foto dari internet (dipakai untuk data dummy).
  final String? imageUrl;

  /// Foto dari galeri/kamera, disimpan sebagai base64 di database (Neon).
  final String? imageBase64;

  const MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    this.imageUrl,
    this.imageBase64,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'price': price,
        'description': description,
        'imageUrl': imageUrl,
        'imageBase64': imageBase64,
      };

  /// Body untuk POST/PUT ke backend (id dibuat & dipegang oleh server).
  Map<String, dynamic> toApiJson() => {
        'name': name,
        'category': category,
        'price': price,
        'description': description,
        'imageUrl': imageUrl,
        'imageBase64': imageBase64,
      };

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        // id dari database berupa angka; di aplikasi tetap dipakai sebagai String.
        id: json['id'].toString(),
        name: json['name'] as String,
        category: json['category'] as String,
        price: (json['price'] as num).toInt(),
        description: (json['description'] as String?) ?? '',
        imageUrl: json['imageUrl'] as String?,
        imageBase64: json['imageBase64'] as String?,
      );
}
