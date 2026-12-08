import 'package:flutter/material.dart';

import '../models/farm_models.dart';
import '../state/farm_controller.dart';

void showGoldenPassSheet(BuildContext context, FarmController controller) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFF1F1633),
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (ctx) => _GoldenPassContent(controller: controller),
  );
}

class _GoldenPassContent extends StatefulWidget {
  final FarmController controller;

  const _GoldenPassContent({required this.controller});

  @override
  State<_GoldenPassContent> createState() => _GoldenPassContentState();
}

class _GoldenPassContentState extends State<_GoldenPassContent> {
  int _tabIndex = 0; // 0 = Rewards, 1 = Missions

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.78,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white30,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 12),
                // Top Header + Tabs
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF342554),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFFFD54F)),
                        ),
                        child: Text(
                          '🏅 ${c.passPoints} امتیاز',
                          style: const TextStyle(
                            color: Color(0xFFFFE082),
                            fontWeight: FontWeight.bold,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      const Spacer(),
                      _TabChip(
                        label: '🎁 جایزه‌ها',
                        selected: _tabIndex == 0,
                        onTap: () => setState(() => _tabIndex = 0),
                      ),
                      const SizedBox(width: 8),
                      _TabChip(
                        label: '🎯 ماموریت‌ها',
                        selected: _tabIndex == 1,
                        badge: c.claimableMissionsCount > 0
                            ? '${c.claimableMissionsCount}'
                            : null,
                        onTap: () => setState(() => _tabIndex = 1),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Golden Ticket Promo Banner
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF8E24AA), Color(0xFFD81B60)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFFFD54F),
                        width: 1.8,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Text('🎫', style: TextStyle(fontSize: 32)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.hasGoldenTicket
                                    ? '✨ بلیط طلایی فصل فعال است!'
                                    : 'بلیط طلایی فصل (۵۰٪ تخفیف ویژه)',
                                style: const TextStyle(
                                  color: Color(0xFFFFE082),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                c.hasGoldenTicket
                                    ? 'مسیر طلایی + ۲۰٪ ظرفیت انبار اضافه برات باز شده!'
                                    : 'جوایز ۳ تا ۵ برابری الماس و سکه در تمام ایستگاه‌ها + ۲۰٪ انبار بیشتر',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!c.hasGoldenTicket)
                          FilledButton(
                            onPressed: c.activateGoldenTicket,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF43A047),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                            child: const Text(
                              'فعال‌سازی\n(تست)',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: _tabIndex == 0
                      ? _buildRewardsTrack(c)
                      : _buildMissionsList(c),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRewardsTrack(FarmController c) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: kPassTiers.length,
      itemBuilder: (context, index) {
        final tier = kPassTiers[index];
        final reached = c.passPoints >= tier.requiredPoints;
        final freeClaimed = c.claimedFreeTiers.contains(tier.tierIndex);
        final goldClaimed = c.claimedGoldTiers.contains(tier.tierIndex);

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF2B1E45),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: reached ? const Color(0xFFFFD54F) : Colors.white12,
              width: reached ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              // Milestone badge
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: reached
                      ? const Color(0xFF43A047)
                      : const Color(0xFF423266),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${tier.requiredPoints}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const Text(
                      'امتیاز',
                      style: TextStyle(color: Colors.white70, fontSize: 9),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Free track reward
              Expanded(
                child: _RewardTile(
                  trackLabel: 'رایگان',
                  rewardLabel: tier.freeLabel,
                  isGold: false,
                  unlocked: reached && tier.freeLabel != null,
                  claimed: freeClaimed,
                  onClaim: () => c.claimPassTier(tier.tierIndex, false),
                ),
              ),
              const SizedBox(width: 8),
              // Golden track reward
              Expanded(
                child: _RewardTile(
                  trackLabel: 'بلیط طلایی',
                  rewardLabel: tier.goldLabel,
                  isGold: true,
                  unlocked: reached && c.hasGoldenTicket,
                  claimed: goldClaimed,
                  onClaim: () => c.claimPassTier(tier.tierIndex, true),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMissionsList(FarmController c) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: c.missions.length,
      itemBuilder: (context, index) {
        final m = c.missions[index];
        final ratio = (m.progress / m.target).clamp(0.0, 1.0);
        final done = m.progress >= m.target;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF2B1E45),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: done && !m.claimed
                  ? const Color(0xFFFFD54F)
                  : Colors.white12,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 7,
                        backgroundColor: Colors.white12,
                        valueColor: AlwaysStoppedAnimation(
                          done
                              ? const Color(0xFF66BB6A)
                              : const Color(0xFFFFD54F),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${m.progress} / ${m.target} • پاداش: +${m.rewardPoints} امتیاز فصل',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              FilledButton(
                onPressed: done && !m.claimed
                    ? () => c.claimMission(m)
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFFB300),
                  foregroundColor: const Color(0xFF2B1E45),
                ),
                child: Text(
                  m.claimed ? 'گرفتی ✓' : (done ? 'دریافت' : 'در حال انجام'),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11.5,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TabChip extends StatelessWidget {
  final String label;
  final bool selected;
  final String? badge;
  final VoidCallback onTap;

  const _TabChip({
    required this.label,
    required this.selected,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: selected
                  ? const Color(0xFFFFB300)
                  : const Color(0xFF342554),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? const Color(0xFF1F1633) : Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          if (badge != null)
            Positioned(
              top: -5,
              left: -5,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RewardTile extends StatelessWidget {
  final String trackLabel;
  final String? rewardLabel;
  final bool isGold;
  final bool unlocked;
  final bool claimed;
  final VoidCallback onClaim;

  const _RewardTile({
    required this.trackLabel,
    required this.rewardLabel,
    required this.isGold,
    required this.unlocked,
    required this.claimed,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    if (rewardLabel == null) {
      return Container(
        height: 62,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          '—',
          style: TextStyle(color: Colors.white24, fontSize: 16),
        ),
      );
    }

    return InkWell(
      onTap: unlocked && !claimed ? onClaim : null,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 62,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: isGold
              ? const Color(0xFF4A2C12)
              : const Color(0xFF1B3B4B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: unlocked && !claimed
                ? const Color(0xFFFFD54F)
                : Colors.white24,
            width: unlocked && !claimed ? 1.8 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              trackLabel,
              style: TextStyle(
                color: isGold ? const Color(0xFFFFD54F) : Colors.white70,
                fontSize: 9.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              claimed ? '✅ دریافت شد' : (unlocked ? rewardLabel! : '🔒 $rewardLabel'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 11.5,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
