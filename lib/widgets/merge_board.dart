import 'package:flutter/material.dart';

import '../models/merge_item.dart';
import '../state/game_controller.dart';
import 'merge_effects.dart';

class MergeBoard extends StatelessWidget {
  final GameController controller;

  const MergeBoard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFD9B991),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF8C5A32), width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: GameController.cols,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
          childAspectRatio: 1.0,
        ),
        itemCount: GameController.boardSize,
        itemBuilder: (context, index) {
          final item = controller.board[index];
          final isSelected = controller.selectedIndex == index;
          final isMerged = controller.lastMergedIndex == index;
          final isNeeded =
              item != null && controller.isItemNeededForOrders(item);
          final isDarkTile = ((index ~/ GameController.cols) +
                  (index % GameController.cols)) %
              2 ==
              0;

          return DragTarget<int>(
            onWillAcceptWithDetails: (details) => details.data != index,
            onAcceptWithDetails: (details) {
              controller.moveOrMerge(details.data, index);
            },
            builder: (context, candidateData, rejectedData) {
              final isHovering = candidateData.isNotEmpty;
              final canMergeHere = isHovering &&
                  controller.canMerge(candidateData.first!, index);

              return GestureDetector(
                onTap: () => controller.onCellTap(index),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        decoration: BoxDecoration(
                          color: canMergeHere
                              ? const Color(0xFFB7F4C8)
                              : isHovering
                                  ? const Color(0xFFFFECB3)
                                  : isDarkTile
                                      ? const Color(0xFFF6E7CE)
                                      : const Color(0xFFFAF0DE),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFFC83E2B)
                                : canMergeHere
                                    ? const Color(0xFF1B6B4A)
                                    : const Color(0xFFD6BE9A),
                            width: isSelected || canMergeHere ? 2.4 : 1,
                          ),
                        ),
                        child: item == null
                            ? null
                            : Draggable<int>(
                                data: index,
                                feedback: Material(
                                  color: Colors.transparent,
                                  child: SizedBox(
                                    width: 62,
                                    height: 62,
                                    child: _BoardItemTile(
                                      item: item,
                                      highlighted: true,
                                      neededForOrder: isNeeded,
                                    ),
                                  ),
                                ),
                                childWhenDragging: Opacity(
                                  opacity: 0.3,
                                  child: _BoardItemTile(
                                    item: item,
                                    neededForOrder: isNeeded,
                                  ),
                                ),
                                child: item.isGenerator
                                    ? GeneratorPulse(
                                        active: controller.energy > 0,
                                        child: _BoardItemTile(item: item),
                                      )
                                    : TweenAnimationBuilder<double>(
                                        key: ValueKey(
                                          '${item.id}_${isMerged ? controller.mergeEffectTick : 0}',
                                        ),
                                        tween: Tween<double>(
                                          begin: isMerged ? 0.65 : 1.0,
                                          end: 1.0,
                                        ),
                                        duration:
                                            const Duration(milliseconds: 340),
                                        curve: Curves.elasticOut,
                                        builder: (context, scale, child) {
                                          return Transform.scale(
                                            scale: scale,
                                            child: child,
                                          );
                                        },
                                        child: _BoardItemTile(
                                          item: item,
                                          neededForOrder: isNeeded,
                                        ),
                                      ),
                              ),
                      ),
                    ),
                    if (isMerged &&
                        item != null &&
                        controller.mergeEffectTick > 0)
                      Positioned.fill(
                        child: SparkleBurst(
                          color: item.def.borderColor,
                          triggerKey: controller.mergeEffectTick,
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _BoardItemTile extends StatelessWidget {
  final BoardItem item;
  final bool highlighted;
  final bool neededForOrder;

  const _BoardItemTile({
    required this.item,
    this.highlighted = false,
    this.neededForOrder = false,
  });

  @override
  Widget build(BuildContext context) {
    final def = item.def;

    return Container(
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: def.bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: neededForOrder ? const Color(0xFF1B6B4A) : def.borderColor,
          width: neededForOrder ? 2.1 : 1.6,
        ),
        boxShadow: highlighted
            ? const [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Stack(
        children: [
          Center(
            child: Text(
              def.emoji,
              style: TextStyle(fontSize: item.isGenerator ? 26 : 24),
            ),
          ),
          if (item.isGenerator)
            Positioned(
              top: 2,
              left: 2,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Color(0xFFF4A226),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.bolt_rounded,
                  size: 11,
                  color: Colors.white,
                ),
              ),
            )
          else ...[
            if (neededForOrder)
              Positioned(
                top: 2,
                left: 2,
                child: Container(
                  padding: const EdgeInsets.all(1.5),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1B6B4A),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 10,
                    color: Colors.white,
                  ),
                ),
              ),
            Positioned(
              bottom: 2,
              right: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: def.borderColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${item.level}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
