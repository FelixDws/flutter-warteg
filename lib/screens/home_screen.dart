import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/dummy_data.dart';
import '../models/menu_item.dart';
import '../services/auth_service.dart';
import '../services/menu_service.dart';
import '../widgets/error_state.dart';
import '../widgets/menu_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _category = 'Semua';
  String _query = '';
  final Map<String, int> _cart = {};

  List<MenuItem> get _filtered => MenuService.instance.items.where((m) {
        final okCategory = _category == 'Semua' || m.category == _category;
        final okQuery =
            m.name.toLowerCase().contains(_query.trim().toLowerCase());
        return okCategory && okQuery;
      }).toList();

  // Menu yang sudah dihapus admin otomatis diabaikan dari keranjang.
  int get _totalItems {
    var n = 0;
    _cart.forEach((id, qty) {
      if (MenuService.instance.byId(id) != null) n += qty;
    });
    return n;
  }

  int get _totalPrice {
    var total = 0;
    _cart.forEach((id, qty) {
      final item = MenuService.instance.byId(id);
      if (item != null) total += item.price * qty;
    });
    return total;
  }

  void _add(MenuItem m) =>
      setState(() => _cart[m.id] = (_cart[m.id] ?? 0) + 1);

  void _remove(MenuItem m) {
    setState(() {
      final current = _cart[m.id] ?? 0;
      if (current <= 1) {
        _cart.remove(m.id);
      } else {
        _cart[m.id] = current - 1;
      }
    });
  }

  // Tarik ke bawah untuk memuat ulang menu dari server.
  Future<void> _refresh() async {
    await MenuService.instance.refresh();
    final error = MenuService.instance.error;
    if (!mounted || error == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(error),
        backgroundColor: AppColors.chili,
        behavior: SnackBarBehavior.floating,
      ));
  }

  Future<void> _checkout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi pesanan'),
        content: Text(
          '$_totalItems item, total ${formatRupiah(_totalPrice)}.\nPesan sekarang?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(100, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Pesan'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(_cart.clear);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(
        content: Text('Pesanan diterima. Sedang disiapkan.'),
        behavior: SnackBarBehavior.floating,
      ));
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;
    final firstName = (user?.name ?? 'Pelanggan').split(' ').first;

    return ListenableBuilder(
      listenable: MenuService.instance,
      builder: (context, _) {
        final svc = MenuService.instance;
        final items = _filtered;
        final totalItems = _totalItems;

        return Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.tile,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      'Halo, $firstName',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Mau makan apa hari ini?',
                      style: TextStyle(color: AppColors.turmeric),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      onChanged: (v) => setState(() => _query = v),
                      decoration: const InputDecoration(
                        hintText: 'Cari menu',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Kategori
            SizedBox(
              height: 56,
              child: ListView.separated(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                scrollDirection: Axis.horizontal,
                itemCount: DummyData.categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final c = DummyData.categories[i];
                  return ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    selectedColor: AppColors.tile,
                    labelStyle: TextStyle(
                      color: _category == c ? Colors.white : AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _category = c),
                  );
                },
              ),
            ),

            // Daftar menu
            Expanded(
              child: svc.items.isEmpty && svc.loading
                  ? const Center(child: CircularProgressIndicator())
                  : svc.items.isEmpty && svc.error != null
                      ? ErrorState(message: svc.error!, onRetry: svc.refresh)
                      : RefreshIndicator(
                          onRefresh: _refresh,
                          child: items.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  children: const [
                                    SizedBox(height: 120),
                                    Center(
                                      child: Text(
                                        'Belum ada menu di sini.\nCoba kategori atau kata kunci lain.',
                                        textAlign: TextAlign.center,
                                        style:
                                            TextStyle(color: AppColors.muted),
                                      ),
                                    ),
                                  ],
                                )
                              : ListView.builder(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding:
                                      const EdgeInsets.fromLTRB(20, 4, 20, 16),
                                  itemCount: items.length,
                                  itemBuilder: (_, i) {
                                    final m = items[i];
                                    return MenuCard(
                                      item: m,
                                      qty: _cart[m.id] ?? 0,
                                      onAdd: () => _add(m),
                                      onRemove: () => _remove(m),
                                    );
                                  },
                                ),
                        ),
            ),

            // Bar keranjang
            if (totalItems > 0)
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE3EAE7))),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$totalItems item',
                            style: const TextStyle(color: AppColors.muted),
                          ),
                          Text(
                            formatRupiah(_totalPrice),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 150,
                      child: FilledButton(
                        onPressed: _checkout,
                        child: const Text('Pesan'),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
