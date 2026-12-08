import 'package:flutter/material.dart';

import '../models/farm_models.dart';
import '../state/farm_controller.dart';

/// 7-day daily login reward modal
void showDailyRewardSheet(BuildContext context, FarmController c) {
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
        final nextDay = c.nextDailyDay;
        final canClaim = c.canClaimDailyReward;
        const rewards = [
          ('روز ۱', '🪙 ۶۰ سکه'),
          ('روز ۲', '💎 ۲ + 🪓 ۱'),
          ('روز ۳', '🪙 ۱۱۰ + 🔩 ۱'),
          ('روز ۴', '💎 ۳ + 🪵 ۱'),
          ('روز ۵', '🪙 ۱۸۰ + 💎 ۲'),
          ('روز ۶', '🪙 ۱۲۰ + ست ابزار'),
          ('روز ۷', '🪙 ۳۰۰ + 💎 ۶ + ابزار'),
        ];

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.brown.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  '🎁 جایزه روزانه دهکده سبز',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1B4332),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'زنجیره حضور شما: ${c.dailyStreak} روز',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.brown.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: List.generate(7, (i) {
                    final dayNum = i + 1;
                    final claimedThisCycle =
                        !canClaim && dayNum <= ((c.dailyStreak - 1) % 7) + 1 ||
                            (canClaim && dayNum < nextDay);
                    final isToday = canClaim && dayNum == nextDay;

                    return Container(
                      width: dayNum == 7 ? 210 : 100,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isToday
                            ? const Color(0xFFFFECB3)
                            : claimedThisCycle
                                ? const Color(0xFFE8F5E9)
                                : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isToday
                              ? const Color(0xFFFF8F00)
                              : claimedThisCycle
                                  ? const Color(0xFF2E7D32)
                                  : Colors.brown.shade200,
                          width: isToday ? 2 : 1.2,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            claimedThisCycle
                                ? '✅ ${rewards[i].$1}'
                                : rewards[i].$1,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: isToday
                                  ? const Color(0xFFE65100)
                                  : const Color(0xFF1B4332),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            rewards[i].$2,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF4E342E),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: canClaim
                        ? () {
                            c.claimDailyReward();
                            Navigator.of(ctx).pop();
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade400,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      canClaim
                          ? '🎁 دریافت جایزه روز $nextDay'
                          : '✅ جایزه امروز دریافت شده! فردا برگرد',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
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
