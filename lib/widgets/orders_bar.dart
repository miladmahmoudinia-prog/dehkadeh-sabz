import 'package:flutter/material.dart';

import '../models/customer_order.dart';
import '../state/game_controller.dart';

class OrdersBar extends StatelessWidget {
  final GameController controller;

  const OrdersBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 108,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: controller.orders.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final order = controller.orders[index];
          final ready = controller.canFulfillOrder(order);
          return _OrderCard(
            order: order,
            ready: ready,
            onServe: () => controller.fulfillOrder(order),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final CustomerOrder order;
  final bool ready;
  final VoidCallback onServe;

  const _OrderCard({
    required this.order,
    required this.ready,
    required this.onServe,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 162,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: ready ? const Color(0xFFE6FAEE) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: ready ? const Color(0xFF1B6B4A) : const Color(0xFFE0D0B8),
          width: ready ? 2.2 : 1.3,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(order.customerEmoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  order.customerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    color: Color(0xFF3E2723),
                  ),
                ),
              ),
              Text(
                '🪙${order.rewardCoins}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFB7791F),
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 4,
                  children: order.requirements.map((req) {
                    final def = req.def;
                    return Tooltip(
                      message: '${def.name} (سطح ${def.level})',
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: def.bgColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: def.borderColor),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(def.emoji,
                                style: const TextStyle(fontSize: 16)),
                            const SizedBox(width: 2),
                            Text(
                              '${def.level}',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: def.borderColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              if (ready)
                ElevatedButton(
                  onPressed: onServe,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1B6B4A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'تحویل',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
