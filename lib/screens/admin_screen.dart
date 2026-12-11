import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/theme.dart';
import '../models/menu_item.dart';
import '../services/menu_service.dart';
import '../widgets/error_state.dart';
import '../widgets/food_image.dart';
import 'menu_form_screen.dart';

/// Halaman admin: lihat, tambah, ubah, dan hapus menu.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ));
  }

  Future<void> _openForm(BuildContext context, [MenuItem? item]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => MenuFormScreen(item: item)),
    );
    if (saved == true && context.mounted) {
      _toast(context, item == null ? 'Menu ditambahkan' : 'Menu diperbarui');
    }
  }

  Future<void> _delete(BuildContext context, MenuItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus menu?'),
        content: Text('${item.name} akan dihapus dari daftar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.chili,
              minimumSize: const Size(100, 44),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await MenuService.instance.remove(item.id);
      if (context.mounted) _toast(context, 'Menu dihapus');
    } on ApiException catch (e) {
      if (context.mounted) _toast(context, e.message);
    }
  }

  Future<void> _reset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kembalikan menu awal?'),
        content: const Text(
          'Semua menu yang kamu tambah atau ubah akan diganti dengan menu bawaan, untuk semua pengguna.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Kembalikan'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await MenuService.instance.resetToDummy();
      if (context.mounted) _toast(context, 'Menu dikembalikan ke awal');
    } on ApiException catch (e) {
      if (context.mounted) _toast(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        backgroundColor: AppColors.chili,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah menu'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: MenuService.instance,
          builder: (context, _) {
            final items = MenuService.instance.items;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 8, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Kelola menu',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                            Text(
                              '${items.length} menu tersimpan di database online',
                              style: const TextStyle(color: AppColors.muted),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _reset(context),
                        icon: const Icon(Icons.restore),
                        tooltip: 'Kembalikan menu awal',
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: items.isEmpty && MenuService.instance.loading
                      ? const Center(child: CircularProgressIndicator())
                      : items.isEmpty && MenuService.instance.error != null
                          ? ErrorState(
                              message: MenuService.instance.error!,
                              onRetry: MenuService.instance.refresh,
                            )
                          : items.isEmpty
                      ? const Center(
                          child: Text(
                            'Belum ada menu.\nTekan "Tambah menu" untuk mulai.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.muted),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                          itemCount: items.length,
                          itemBuilder: (_, i) {
                            final m = items[i];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: const Color(0xFFE3EAE7)),
                              ),
                              child: Row(
                                children: [
                                  FoodImage(
                                    imageUrl: m.imageUrl,
                                    imageBase64: m.imageBase64,
                                    width: 64,
                                    height: 64,
                                    borderRadius: 12,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          m.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15,
                                            color: AppColors.ink,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${m.category}  •  ${formatRupiah(m.price)}',
                                          style: const TextStyle(
                                            color: AppColors.muted,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _openForm(context, m),
                                    icon: const Icon(Icons.edit_outlined),
                                    color: AppColors.tile,
                                    tooltip: 'Ubah ${m.name}',
                                  ),
                                  IconButton(
                                    onPressed: () => _delete(context, m),
                                    icon: const Icon(Icons.delete_outline),
                                    color: AppColors.chili,
                                    tooltip: 'Hapus ${m.name}',
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
