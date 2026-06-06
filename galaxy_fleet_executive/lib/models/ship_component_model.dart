import 'package:equatable/equatable.dart';

/// Classification of installable ship modules.
enum ShipComponentType {
  weapon,
  shield,
  engine,
  utility,
}

/// A modular part that can be fitted into a [ShipBlueprintModel] grid slot.
class ShipComponentModel extends Equatable {
  const ShipComponentModel({
    required this.id,
    required this.name,
    required this.type,
    required this.weight,
    required this.energyDraw,
    required this.primaryStatBonus,
    this.description,
    this.rarity = ComponentRarity.common,
  });

  final String id;
  final String name;
  final ShipComponentType type;
  final double weight;
  final double energyDraw;

  /// Typed bonus applied to the ship's primary stat for this component category.
  final ComponentStatBonus primaryStatBonus;
  final String? description;
  final ComponentRarity rarity;

  ShipComponentModel copyWith({
    String? id,
    String? name,
    ShipComponentType? type,
    double? weight,
    double? energyDraw,
    ComponentStatBonus? primaryStatBonus,
    String? description,
    ComponentRarity? rarity,
  }) {
    return ShipComponentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      weight: weight ?? this.weight,
      energyDraw: energyDraw ?? this.energyDraw,
      primaryStatBonus: primaryStatBonus ?? this.primaryStatBonus,
      description: description ?? this.description,
      rarity: rarity ?? this.rarity,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'weight': weight,
        'energyDraw': energyDraw,
        'primaryStatBonus': primaryStatBonus.toJson(),
        'description': description,
        'rarity': rarity.name,
      };

  factory ShipComponentModel.fromJson(Map<String, dynamic> json) {
    return ShipComponentModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type: ShipComponentType.values.byName(json['type'] as String),
      weight: (json['weight'] as num).toDouble(),
      energyDraw: (json['energyDraw'] as num).toDouble(),
      primaryStatBonus: ComponentStatBonus.fromJson(
        json['primaryStatBonus'] as Map<String, dynamic>,
      ),
      description: json['description'] as String?,
      rarity: ComponentRarity.values.byName(
        (json['rarity'] as String?) ?? ComponentRarity.common.name,
      ),
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        weight,
        energyDraw,
        primaryStatBonus,
        description,
        rarity,
      ];
}

enum ComponentRarity { common, uncommon, rare, epic, legendary }

/// Stat contribution keyed by the component's functional role.
class ComponentStatBonus extends Equatable {
  const ComponentStatBonus({
    this.damage = 0,
    this.shieldCapacity = 0,
    this.speed = 0,
    this.utilityRating = 0,
    this.healthBonus = 0,
  });

  final double damage;
  final double shieldCapacity;
  final double speed;
  final double utilityRating;
  final double healthBonus;

  Map<String, dynamic> toJson() => {
        'damage': damage,
        'shieldCapacity': shieldCapacity,
        'speed': speed,
        'utilityRating': utilityRating,
        'healthBonus': healthBonus,
      };

  factory ComponentStatBonus.fromJson(Map<String, dynamic> json) {
    return ComponentStatBonus(
      damage: (json['damage'] as num?)?.toDouble() ?? 0,
      shieldCapacity: (json['shieldCapacity'] as num?)?.toDouble() ?? 0,
      speed: (json['speed'] as num?)?.toDouble() ?? 0,
      utilityRating: (json['utilityRating'] as num?)?.toDouble() ?? 0,
      healthBonus: (json['healthBonus'] as num?)?.toDouble() ?? 0,
    );
  }

  ComponentStatBonus operator +(ComponentStatBonus other) {
    return ComponentStatBonus(
      damage: damage + other.damage,
      shieldCapacity: shieldCapacity + other.shieldCapacity,
      speed: speed + other.speed,
      utilityRating: utilityRating + other.utilityRating,
      healthBonus: healthBonus + other.healthBonus,
    );
  }

  @override
  List<Object?> get props =>
      [damage, shieldCapacity, speed, utilityRating, healthBonus];
}
