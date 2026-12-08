import 'package:flutter/material.dart';

import '../models/farm_models.dart';
import '../state/farm_controller.dart';

/// 7-day daily login reward sleek landscape dialog
void showDailyRewardSheet(BuildContext context, FarmController c) {
  showDialog(
    context: context,
    barrierColor: Colors.black54,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
      child: AnimatedBuilder(
        animation: c,
        builder: (_, __) {
          final nextDay = c.nextDailyDay;
          final canClaim = c.canClaimDailyReward;
          final now = DateTime.now();
          final tomorrow = DateTime(now.year, now.month, now.day + 1);
          final rem = tomorrow.difference(now);
          final hh = rem.inHours.toString().padLeft(2, '0');
          final mm = (rem.inMinutes % 60).toString().padLeft(2, '0');
          final ss = (rem.inSeconds % 60).toString().padLeft(2, '0');

          const rewards = [
            ('روز ۱', '🪙', 'x60'),
            ('روز ۲', '💎', 'x2'),
            ('روز ۳', '🪙', 'x110'),
            ('روز ۴', '💎', 'x3'),
            ('روز ۵', '💎', 'x2 + 🪙180'),
            ('روز ۶', '🧰', 'ست ابزار'),
            ('روز ۷', '💎', 'x6 + 🪙300'),
          ];

          return ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680, maxHeight: 340),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF9EA7B8),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFF394252),
                      width: 2.5,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black54,
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'جوایز روزانه',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black45,
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Deep navy inner panel
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0A1426),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF23324D),
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: 7,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: 10),
                                  itemBuilder: (_, i) {
                                    final dayNum = i + 1;
                                    final claimedThisCycle = (!canClaim &&
                                            dayNum <=
                                                ((c.dailyStreak - 1) % 7) +
                                                    1) ||
                                        (canClaim && dayNum < nextDay);
                                    final isToday =
                                        canClaim && dayNum == nextDay;
                                    final isActive =
                                        isToday ||
                                            (!canClaim &&
                                                dayNum ==
                                                    ((c.dailyStreak - 1) % 7) +
                                                        1);

                                    return GestureDetector(
                                      onTap: isToday
                                          ? () => c.claimDailyReward()
                                          : null,
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Container(
                                            width: 96,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: isActive
                                                    ? const [
                                                        Color(0xFF3E7096),
                                                        Color(0xFF264866),
                                                      ]
                                                    : const [
                                                        Color(0xFF2C3648),
                                                        Color(0xFF1F2736),
                                                      ],
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: isActive
                                                    ? const Color(0xFF4CF8FF)
                                                    : const Color(0xFF475569),
                                                width: isActive ? 2.8 : 1.4,
                                              ),
                                              boxShadow: isActive
                                                  ? const [
                                                      BoxShadow(
                                                        color:
                                                            Color(0x664CF8FF),
                                                        blurRadius: 10,
                                                      ),
                                                    ]
                                                  : null,
                                            ),
                                            child: Column(
                                              children: [
                                                Container(
                                                  width: double.infinity,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: isActive
                                                        ? const Color(
                                                            0xFF4CF8FF)
                                                        : const Color(
                                                            0xFF1A2230),
                                                    borderRadius:
                                                        const BorderRadius
                                                            .vertical(
                                                      top: Radius.circular(9),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    rewards[i].$1,
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: isActive
                                                          ? const Color(
                                                              0xFF0A1426)
                                                          : Colors.white60,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child: Center(
                                                    child: Opacity(
                                                      opacity: isActive ||
                                                              claimedThisCycle
                                                          ? 1.0
                                                          : 0.55,
                                                      child: Text(
                                                        rewards[i].$2,
                                                        style: const TextStyle(
                                                          fontSize: 34,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                    bottom: 8,
                                                    left: 4,
                                                    right: 4,
                                                  ),
                                                  child: Text(
                                                    rewards[i].$3,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 12.5,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: isActive
                                                          ? Colors.white
                                                          : Colors.white70,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (claimedThisCycle)
                                            const Positioned(
                                              bottom: -6,
                                              left: 0,
                                              right: 0,
                                              child: Center(
                                                child: Icon(
                                                  Icons.check_rounded,
                                                  color: Color(0xFF76FF03),
                                                  size: 30,
                                                  shadows: [
                                                    Shadow(
                                                      color: Colors.black,
                                                      blurRadius: 6,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 8),
                              canClaim
                                  ? ElevatedButton(
                                      onPressed: () => c.claimDailyReward(),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF00C853),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 28,
                                          vertical: 6,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                      ),
                                      child: Text(
                                        '🎁 دریافت جایزه روز $nextDay',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    )
                                  : Text(
                                      '$hh:$mm:$ss دیگه برگرد تا جایزتو بگیری',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Bottom Coins & Gems pills
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _balancePill('🪙', '${c.coins}'),
                          const SizedBox(width: 14),
                          _balancePill('💎', '${c.gems}'),
                        ],
                      ),
                    ],
                  ),
                ),
                // Top-right red close button
                Positioned(
                  top: -12,
                  right: -10,
                  child: GestureDetector(
                    onTap: () => Navigator.of(ctx).pop(),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF394252),
                          width: 2.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Color(0xFFB71C1C),
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

Widget _balancePill(String emoji, String value) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0xFF566378),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFF394252), width: 1.5),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 15)),
        const SizedBox(width: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    ),
  );
}

/// Busy crop plot sheet with instant gem speed-up
void showBusyPlotSheet(
  BuildContext context,
  FarmController c,
  PlacedStructure plot,
) {
  showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFFFFF8E7),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => AnimatedBuilder(
      animation: c,
      builder: (_, __) {
        if (!plot.isBusy || plot.activeItem == null) {
          return const SizedBox.shrink();
        }
        final item = kFarmItems[plot.activeItem!]!;
        final remaining = plot.remainingSeconds(c.nowMs);
        final gemCost = c.speedUpGemCost(plot);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${item.emoji} ${item.name} در حال رشد',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B4332),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  remaining > 0
                      ? 'زمان باقی‌مانده: ${formatDuration(remaining)}'
                      : 'آماده برداشت است!',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Colors.brown.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: c.gems >= gemCost && remaining > 0
                            ? () {
                                c.speedUpStructure(plot);
                                Navigator.of(ctx).pop();
                              }
                            : null,
                        icon: const Text('⚡', style: TextStyle(fontSize: 16)),
                        label: Text(
                          'تکمیل فوری (💎 $gemCost)',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1565C0),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        c.startMoving(plot);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF5D4037),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('جابه‌جایی'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// Settings, Day/Night selector, quick guide, and village reset
void showSettingsAndGuideSheet(BuildContext context, FarmController c) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFFFFF8E7),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (ctx) => AnimatedBuilder(
      animation: c,
      builder: (_, __) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.brown.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  '⚙️ تنظیمات و راهنمای دهکده سبز',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B4332),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  '🌅 چرخه روز و شب گیلان',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: Color(0xFF3E2723),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _phaseChip(c, DayTimePhase.auto, '🕒 خودکار'),
                    _phaseChip(c, DayTimePhase.day, '☀️ روز'),
                    _phaseChip(c, DayTimePhase.sunset, '🌅 غروب'),
                    _phaseChip(c, DayTimePhase.night, '🌙 شب + کرم شب‌تاب'),
                  ],
                ),
                const SizedBox(height: 14),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    '🌧️ باران بهاری گیلان',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                      color: Color(0xFF3E2723),
                    ),
                  ),
                  subtitle: const Text(
                    'سرعت رشد محصولات و تولید کارگاه‌ها را ۱۵٪ بیشتر می‌کند',
                    style: TextStyle(fontSize: 11.5),
                  ),
                  activeColor: const Color(0xFF1565C0),
                  value: c.isRaining,
                  onChanged: (_) => c.toggleWeather(),
                ),
                const Divider(),
                const Text(
                  '📖 راهنمای سریع بازی',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: Color(0xFF1B4332),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  '• روی زمین‌های کشاورزی بزنید تا برنج هاشمی، چای، گوجه و بادمجان بکارید.\n'
                  '• از منوی ساخت‌وساز، مرغداری، گاوداری، آشپزخانه محلی، استخر ماهی و اسکله خزر بسازید.\n'
                  '• سفارش روستایی‌ها را تحویل دهید یا محصولات اضافی را در دکه کنار جاده بفروشید.\n'
                  '• با اهالی در حال قدم زدن صحبت کنید و زمین‌های قفل اطراف روستا را باز کنید!',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.6,
                    color: Color(0xFF4E342E),
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: ctx,
                      builder: (dCtx) => AlertDialog(
                        title: const Text('شروع مجدد دهکده؟'),
                        content: const Text(
                          'تمام پیشرفت فعلی، سکه‌ها و ساختمان‌ها پاک می‌شود و بازی از سطح ۱ شروع می‌شود.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(dCtx).pop(false),
                            child: const Text('انصراف'),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.of(dCtx).pop(true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.shade700,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('بله، از نو شروع کن'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await c.resetVillage();
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    }
                  },
                  icon: const Icon(Icons.restart_alt, size: 18),
                  label: const Text('شروع مجدد دهکده (Reset)'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                    side: BorderSide(color: Colors.red.shade300),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

Widget _phaseChip(FarmController c, DayTimePhase phase, String label) {
  final selected = c.dayTimePreference == phase;
  return ChoiceChip(
    label: Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: selected ? Colors.white : const Color(0xFF3E2723),
      ),
    ),
    selected: selected,
    selectedColor: const Color(0xFF1B4332),
    backgroundColor: Colors.white,
    onSelected: (_) => c.setDayTime(phase),
  );
}
