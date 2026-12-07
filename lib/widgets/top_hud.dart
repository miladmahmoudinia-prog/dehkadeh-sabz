import 'package:flutter/material.dart';

import '../state/game_controller.dart';

class TopHud extends StatelessWidget {
  final GameController controller;
  final VoidCallback onShopTap;
  final VoidCallback onBookTap;

  const TopHud({
    super.key,
    required this.controller,
    required this.onShopTap,
    required this.onBookTap,
  });

  @override
  Widget build(BuildContext context) {
    final xpProgress =
        (controller.xp / controller.xpToNextLevel).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFF1B6B4A),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Level & XP
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF145238),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFF4A226), width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('⭐', style: TextStyle(fontSize: 15)),
                const SizedBox(width: 4),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'سطح ${controller.level}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 2),
                    SizedBox(
                      width: 42,
                      height: 5,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: xpProgress,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFF4A226),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          // Energy
          Expanded(
            child: _StatPill(
              icon: '⚡',
              value: '${controller.energy}/${GameController.maxEnergy}',
              subtext: controller.energy < GameController.maxEnergy
                  ? '${controller.secondsUntilNextEnergy}ث'
                  : 'پُر',
              accentColor: const Color(0xFF38BDF8),
            ),
          ),
          const SizedBox(width: 6),
          // Coins
          Expanded(
            child: _StatPill(
              icon: '🪙',
              value: '${controller.coins}',
              subtext: 'سکه',
              accentColor: const Color(0xFFF4A226),
            ),
          ),
          const SizedBox(width: 6),
          // Discovery Book button
          _HudIconButton(
            icon: Icons.menu_book_rounded,
            color: const Color(0xFFF4A226),
            tooltip: 'کتابچهٔ دستورپخت',
            onTap: onBookTap,
          ),
          const SizedBox(width: 5),
          // Shop button
          _HudIconButton(
            icon: Icons.storefront_rounded,
            color: const Color(0xFFC83E2B),
            tooltip: 'فروشگاه',
            onTap: onShopTap,
          ),
        ],
      ),
    );
  }
}

class _HudIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const _HudIconButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String icon;
  final String value;
  final String subtext;
  final Color accentColor;

  const _StatPill({
    required this.icon,
    required this.value,
    required this.subtext,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF145238),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.7),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(icon, style: const TextStyle(fontSize: 15)),
          const SizedBox(width: 4),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
                Text(
                  subtext,
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
