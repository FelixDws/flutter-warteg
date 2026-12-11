import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/menu_item.dart';
import 'food_image.dart';

class MenuCard extends StatelessWidget {
  final MenuItem item;
  final int qty;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const MenuCard({
    super.key,
    required this.item,
    required this.qty,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3EAE7)),
      ),
      child: Row(
        children: [
          FoodImage(
            imageUrl: item.imageUrl,
            imageBase64: item.imageBase64,
            width: 84,
            height: 84,
            borderRadius: 14,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatRupiah(item.price),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.chili,
                        ),
                      ),
                    ),
                    if (qty == 0)
                      IconButton.filled(
                        onPressed: onAdd,
                        style: IconButton.styleFrom(
                            backgroundColor: AppColors.tile),
                        icon: const Icon(Icons.add, color: Colors.white),
                        tooltip: 'Tambah ${item.name}',
                      )
                    else
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton.outlined(
                            onPressed: onRemove,
                            icon: const Icon(Icons.remove),
                            tooltip: 'Kurangi ${item.name}',
                          ),
                          SizedBox(
                            width: 26,
                            child: Text(
                              '$qty',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          IconButton.filled(
                            onPressed: onAdd,
                            style: IconButton.styleFrom(
                                backgroundColor: AppColors.tile),
                            icon: const Icon(Icons.add, color: Colors.white),
                            tooltip: 'Tambah ${item.name}',
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
