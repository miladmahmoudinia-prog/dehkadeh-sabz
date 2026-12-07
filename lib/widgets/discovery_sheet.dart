import 'package:flutter/material.dart';

import '../models/merge_item.dart';
import '../state/game_controller.dart';

class DiscoverySheet extends StatelessWidget {
  final GameController controller;

  const DiscoverySheet({super.key, required this.controller});

  static const Map<ItemChain, String> _chainTitles = {
    ItemChain.kebab: 'زنجیره کباب‌های مَش‌رجب 🔥',
    ItemChain.sides: 'مخلفات و سفره گیلانی 🌿',
    ItemChain.drinks: 'نوشیدنی‌های محلی 🫖',
  };

  @override
  Widget build(BuildContext context) {
    final totalDiscoverable = ItemCatalog.chains.values
        .fold<int>(0, (sum, list) => sum + list.length - 1);
    final discoveredCount = controller.discoveredKeys.length;
    final progress = totalDiscoverable == 0
        ? 0.0
        : (discoveredCount / totalDiscoverable).clamp(0.0, 1.0);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      maxChildSize: 0.9,
      minChildSize: 0.45,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFFDF6E9),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD6BE9A),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                child: Row(
                  children: [
                    const Text(
                      'کتابچهٔ دستورپخت مَش‌رجب 📖',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B6B4A),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6FAEE),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF1B6B4A)),
                      ),
                      child: Text(
                        '$discoveredCount / $totalDiscoverable',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Color(0xFF1B6B4A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: const Color(0xFFE6D5BC),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFFF4A226),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  children: ItemChain.values.map((chain) {
                    final items = ItemCatalog.chains[chain]!
                        .where((d) => !d.isGenerator)
                        .toList();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _chainTitles[chain] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF3E2723),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: items.map((def) {
                              final unlocked = controller.isDiscovered(
                                def.chain,
                                def.level,
                              );
                              return Container(
                                width: 98,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: unlocked
                                      ? def.bgColor
                                      : const Color(0xFFECE2D0),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: unlocked
                                        ? def.borderColor
                                        : const Color(0xFFCBBBA0),
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      unlocked ? def.emoji : '❓',
                                      style: const TextStyle(fontSize: 26),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      unlocked ? def.name : 'قفل است',
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: unlocked
                                            ? const Color(0xFF3E2723)
                                            : const Color(0xFF8D7B68),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'سطح ${def.level}',
                                      style: TextStyle(
                                        fontSize: 9,
                                        color: unlocked
                                            ? def.borderColor
                                            : const Color(0xFF9C8B7A),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
