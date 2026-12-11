import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../core/api_client.dart';
import '../core/theme.dart';
import '../data/dummy_data.dart';
import '../models/menu_item.dart';
import '../services/menu_service.dart';
import '../widgets/food_image.dart';

/// Form tambah / ubah menu (dipakai admin).
class MenuFormScreen extends StatefulWidget {
  final MenuItem? item; // null = tambah baru

  const MenuFormScreen({super.key, this.item});

  @override
  State<MenuFormScreen> createState() => _MenuFormScreenState();
}

class _MenuFormScreenState extends State<MenuFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _descCtrl;
  late String _category;
  String? _imageUrl;
  String? _imageBase64;
  bool _saving = false;

  bool get _isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    final m = widget.item;
    _nameCtrl = TextEditingController(text: m?.name ?? '');
    _priceCtrl = TextEditingController(text: m?.price.toString() ?? '');
    _descCtrl = TextEditingController(text: m?.description ?? '');
    _category = m?.category ?? DummyData.inputCategories.first;
    _imageUrl = m?.imageUrl;
    _imageBase64 = m?.imageBase64;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  bool get _hasPhoto =>
      (_imageBase64 != null && _imageBase64!.isNotEmpty) ||
      (_imageUrl != null && _imageUrl!.isNotEmpty);

  Future<void> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 75,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      setState(() {
        _imageBase64 = base64Encode(bytes);
        _imageUrl = null;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(
          content: Text('Foto tidak bisa diambil. Coba pilih dari galeri.'),
          backgroundColor: AppColors.chili,
          behavior: SnackBarBehavior.floating,
        ));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final item = MenuItem(
      id: widget.item?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameCtrl.text.trim(),
      category: _category,
      price: int.parse(_priceCtrl.text.trim()),
      description: _descCtrl.text.trim(),
      imageUrl: _imageUrl,
      imageBase64: _imageBase64,
    );

    try {
      if (_isEdit) {
        await MenuService.instance.update(item);
      } else {
        await MenuService.instance.add(item);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.chili,
          behavior: SnackBarBehavior.floating,
        ));
      return;
    }
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah menu' : 'Tambah menu')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Foto
                    FoodImage(
                      imageUrl: _imageUrl,
                      imageBase64: _imageBase64,
                      width: double.infinity,
                      height: 200,
                      borderRadius: 16,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pick(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text('Galeri'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pick(ImageSource.camera),
                            icon: const Icon(Icons.photo_camera_outlined),
                            label: const Text('Kamera'),
                          ),
                        ),
                        if (_hasPhoto) ...[
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () => setState(() {
                              _imageUrl = null;
                              _imageBase64 = null;
                            }),
                            icon: const Icon(Icons.delete_outline),
                            color: AppColors.chili,
                            tooltip: 'Hapus foto',
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _nameCtrl,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nama makanan',
                        prefixIcon: Icon(Icons.restaurant_menu),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama makanan wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    // ignore: deprecated_member_use
                    DropdownButtonFormField<String>(
                      // ignore: deprecated_member_use
                      value: _category,
                      decoration: const InputDecoration(
                        labelText: 'Kategori',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: DummyData.inputCategories
                          .map((c) =>
                              DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _category = v);
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Harga',
                        prefixText: 'Rp ',
                        prefixIcon: Icon(Icons.payments_outlined),
                      ),
                      validator: (v) {
                        final value = int.tryParse(v?.trim() ?? '');
                        if (value == null) return 'Harga wajib diisi';
                        if (value <= 0) return 'Harga harus lebih dari 0';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi singkat',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Text(_isEdit ? 'Simpan perubahan' : 'Simpan menu'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
