import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Menampilkan foto makanan dari base64 (upload admin) atau URL (data dummy).
/// Kalau tidak ada foto / gagal dimuat, tampil ikon placeholder.
class FoodImage extends StatelessWidget {
  final String? imageUrl;
  final String? imageBase64;
  final double? width;
  final double? height;
  final double borderRadius;

  const FoodImage({
    super.key,
    this.imageUrl,
    this.imageBase64,
    this.width,
    this.height,
    this.borderRadius = 0,
  });

  Widget _placeholder({bool loading = false}) => Container(
        color: AppColors.tile.withAlpha(20),
        alignment: Alignment.center,
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(Icons.restaurant, color: AppColors.tile.withAlpha(140)),
      );

  Widget _buildImage() {
    if (imageBase64 != null && imageBase64!.isNotEmpty) {
      try {
        return Image.memory(
          base64Decode(imageBase64!),
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => _placeholder(),
        );
      } catch (_) {
        return _placeholder();
      }
    }
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        // Wikimedia meminta User-Agent yang jelas (tidak berlaku di web).
        headers: kIsWeb ? null : const {'User-Agent': 'WartegApp/1.0'},
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : _placeholder(loading: true),
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }
    return _placeholder();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(width: width, height: height, child: _buildImage()),
    );
  }
}
