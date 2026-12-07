import 'package:flutter/material.dart';

import '../state/game_controller.dart';
import '../widgets/discovery_sheet.dart';
import '../widgets/mash_rajab_banner.dart';
import '../widgets/merge_board.dart';
import '../widgets/merge_effects.dart';
import '../widgets/orders_bar.dart';
import '../widgets/top_hud.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameController _controller;
  bool _showingLevelUpDialog = false;

  @override
  void initState() {
    super.initState();
    _controller = GameController();
    _controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    final newLevel = _controller.pendingLevelUp;
    if (newLevel != null && !_showingLevelUpDialog && mounted) {
      _showingLevelUpDialog = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _showLevelUpDialog(newLevel);
      });
    }
  }

  Future<void> _showLevelUpDialog(int newLevel) async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFDF6E9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFFF4A226), width: 2.5),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFC83E2B), width: 3),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  'assets/images/mash_rajab.webp',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Text('👨🏻‍🍳', style: TextStyle(fontSize: 42)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'تبریک! سطح $newLevel باز شد! 🎉',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B6B4A),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'دمت گرم برار! انرژی کاملاً پُر شد و ۲۵ سکهٔ طلا جایزه گرفتی!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF3E2723),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1B6B4A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'بزن بریم پای منقل! 🔥',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      },
    );
    _showingLevelUpDialog = false;
    _controller.clearPendingLevelUp();
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  void _openDiscoveryBook() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DiscoverySheet(controller: _controller),
    );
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
            return SingleChildScrollView(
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
                  const SizedBox(height: 14),
                  _ShopTile(
                    icon: '⚡',
                    title: 'بسته ۵۰ انرژی تازه',
                    subtitle: 'مناسب برای کباب‌پزی بی‌وقفه!',
                    priceText: '۲۰ 🪙',
                    enabled: _controller.coins >= 20 &&
                        _controller.energy < GameController.maxEnergy,
                    onBuy: _controller.buyEnergyPack,
                  ),
                  const SizedBox(height: 8),
                  _ShopTile(
                    icon: '🔋',
                    title: 'شارژ کامل انرژی (۱۰۰٪)',
                    subtitle: 'انرژی رو تا آخر پُر کن!',
                    priceText: '۳۵ 🪙',
                    enabled: _controller.coins >= 35 &&
                        _controller.energy < GameController.maxEnergy,
                    onBuy: _controller.buyFullEnergyPack,
                  ),
                  const SizedBox(height: 8),
                  _ShopTile(
                    icon: '🔄',
                    title: 'تازه‌سازی سفارش‌ها',
                    subtitle: 'مشتری‌های جدید با سفارش تازه بیان!',
                    priceText: '۱۰ 🪙',
                    enabled: _controller.coins >= 10,
                    onBuy: _controller.refreshOrders,
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    value: _controller.soundEnabled,
                    onChanged: (_) => _controller.toggleSound(),
                    title: const Text(
                      'صدا و لرزش لمسی (Haptics)',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    activeTrackColor: const Color(0xFF1B6B4A),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  const SizedBox(height: 6),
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
            child: Stack(
              children: [
                Column(
                  children: [
                    TopHud(
                      controller: _controller,
                      onShopTap: _openShopSheet,
                      onBookTap: _openDiscoveryBook,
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                    icon: const Icon(
                                      Icons.sell_outlined,
                                      size: 16,
                                    ),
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
                // Floating reward feedback
                Positioned(
                  top: 120,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: FloatingRewardBanner(
                      text: _controller.lastRewardText,
                      triggerKey: _controller.rewardTick,
                    ),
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

class _ShopTile extends StatelessWidget {
  final String icon;
  final String title;
  final String subtitle;
  final String priceText;
  final bool enabled;
  final VoidCallback onBuy;

  const _ShopTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.priceText,
    required this.enabled,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE6C79C)),
      ),
      leading: Text(icon, style: const TextStyle(fontSize: 26)),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
      trailing: ElevatedButton(
        onPressed: enabled ? onBuy : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1B6B4A),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
        child: Text(priceText),
      ),
    );
  }
}
