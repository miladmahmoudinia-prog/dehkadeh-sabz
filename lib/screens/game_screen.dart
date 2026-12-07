import 'package:flutter/material.dart';

import '../state/game_controller.dart';
import '../widgets/mash_rajab_banner.dart';
import '../widgets/merge_board.dart';
import '../widgets/orders_bar.dart';
import '../widgets/top_hud.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameController _controller;

  @override
  void initState() {
    super.initState();
    _controller = GameController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openShopSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFFFDF6E9),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'فروشگاه بازار رشت 🏮',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B6B4A),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    tileColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: Color(0xFFE6C79C)),
                    ),
                    leading: const Text('⚡', style: TextStyle(fontSize: 28)),
                    title: const Text(
                      'بسته ۵۰ انرژی تازه',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text('مناسب برای کباب‌پزی بی‌وقفه!'),
                    trailing: ElevatedButton(
                      onPressed: _controller.coins >= 20 &&
                              _controller.energy < GameController.maxEnergy
                          ? () {
                              _controller.buyEnergyPack();
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B6B4A),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('۲۰ 🪙'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      Navigator.of(context).pop();
                      await _controller.resetGame();
                    },
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('شروع مجدد بازی'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFC83E2B),
                      side: const BorderSide(color: Color(0xFFC83E2B)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final selectedIdx = _controller.selectedIndex;
        final selectedItem =
            selectedIdx != null ? _controller.board[selectedIdx] : null;

        return Scaffold(
          backgroundColor: const Color(0xFFFDF6E9),
          body: SafeArea(
            child: Column(
              children: [
                TopHud(
                  controller: _controller,
                  onShopTap: _openShopSheet,
                ),
                MashRajabBanner(quote: _controller.mashRajabQuote),
                OrdersBar(controller: _controller),
                Expanded(
                  child: MergeBoard(controller: _controller),
                ),
                // Bottom Item Info Bar
                Container(
                  margin: const EdgeInsets.fromLTRB(12, 4, 12, 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE0D0B8)),
                  ),
                  child: selectedItem == null
                      ? const Row(
                          children: [
                            Text('💡', style: TextStyle(fontSize: 20)),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'روی منقل، سبد یا یخچال بزن تا مواد بیاد؛ بعد دو تای هم‌شکل رو بکش روی هم!',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF5D4037),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Text(
                              selectedItem.def.emoji,
                              style: const TextStyle(fontSize: 24),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selectedItem.isGenerator
                                        ? '${selectedItem.def.name} (تولیدکننده)'
                                        : '${selectedItem.def.name} - سطح ${selectedItem.level}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: Color(0xFF3E2723),
                                    ),
                                  ),
                                  Text(
                                    selectedItem.isGenerator
                                        ? 'برای تولید ماده جدید رویش ضربه بزن (۱ انرژی)'
                                        : selectedItem.canUpgrade
                                            ? 'با یکی مثل خودش ادغامش کن تا ارتقا پیدا کنه!'
                                            : 'بالاترین سطح این زنجیره! عالیه!',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF795548),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!selectedItem.isGenerator)
                              TextButton.icon(
                                onPressed: _controller.sellSelectedItem,
                                icon: const Icon(Icons.sell_outlined, size: 16),
                                label: Text(
                                  'فروش (${selectedItem.def.sellCoins} 🪙)',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFFC83E2B),
                                ),
                              ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
