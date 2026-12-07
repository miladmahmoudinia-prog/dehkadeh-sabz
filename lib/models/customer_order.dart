import 'merge_item.dart';

class OrderRequirement {
  final ItemChain chain;
  final int level;

  const OrderRequirement({
    required this.chain,
    required this.level,
  });

  MergeItemDef get def => ItemCatalog.get(chain, level);

  Map<String, dynamic> toJson() => {
        'chain': chain.index,
        'level': level,
      };

  factory OrderRequirement.fromJson(Map<String, dynamic> json) =>
      OrderRequirement(
        chain: ItemChain.values[json['chain'] as int],
        level: json['level'] as int,
      );
}

class CustomerOrder {
  final String id;
  final String customerName;
  final String customerEmoji;
  final List<OrderRequirement> requirements;
  final int rewardCoins;
  final int rewardXp;

  const CustomerOrder({
    required this.id,
    required this.customerName,
    required this.customerEmoji,
    required this.requirements,
    required this.rewardCoins,
    required this.rewardXp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'customerName': customerName,
        'customerEmoji': customerEmoji,
        'requirements': requirements.map((e) => e.toJson()).toList(),
        'rewardCoins': rewardCoins,
        'rewardXp': rewardXp,
      };

  factory CustomerOrder.fromJson(Map<String, dynamic> json) => CustomerOrder(
        id: json['id'] as String,
        customerName: json['customerName'] as String,
        customerEmoji: json['customerEmoji'] as String,
        requirements: (json['requirements'] as List<dynamic>)
            .map((e) => OrderRequirement.fromJson(e as Map<String, dynamic>))
            .toList(),
        rewardCoins: json['rewardCoins'] as int,
        rewardXp: json['rewardXp'] as int,
      );
}
