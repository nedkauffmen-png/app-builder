import 'package:cloud_firestore/cloud_firestore.dart';

/// Classification that determines baseline visual display in the Ship Yard.
enum ShipClass { fighter, destroyer, battlecruiser, dreadnought }

extension ShipClassLabel on ShipClass {
  String get label => switch (this) {
        ShipClass.fighter => 'Fighter',
        ShipClass.destroyer => 'Destroyer',
        ShipClass.battlecruiser => 'Battlecruiser',
        ShipClass.dreadnought => 'Dreadnought',
      };

  String get description => switch (this) {
        ShipClass.fighter => 'High speed, high pierce probability, low armor.',
        ShipClass.destroyer =>
          'Balanced combat profile for general engagements.',
        ShipClass.battlecruiser =>
          'Heavy firepower with reinforced plating.',
        ShipClass.dreadnought =>
          'Maximum tonnage and damage output. Near-impenetrable hull.',
      };
}

/// Represents a player-buildable fleet archetype with combat stats used by
/// [CombatSimulator].
///
/// Combat formulas:
///   Damage Dealt = (laserWeaponStat * factionDamageMod) − (defenderShield * 0.15)
///   Shield Pierce Chance = speedStat / defenderTotalWeight
class BlueprintModel {
  final String id;
  final String name;
  final ShipClass shipClass;

  /// Base attack power of the fleet's laser array.
  final double laserWeaponStat;

  /// Determines the probability of bypassing enemy shields.
  /// Higher speed = better pierce against heavy targets.
  final double speedStat;

  /// Total mass of the fleet. Heavier fleets are harder for fast enemies to pierce.
  final double totalWeight;

  /// Passive damage mitigation. Reduces incoming damage by (shieldCapacity * 0.15).
  final double shieldCapacity;

  final double maxHealth;

  /// Multiplier applied to laser damage. 1.0 = 100%; 1.2 = 20% bonus.
  final double factionDamageMod;

  // Build costs
  final int requiredCredits;
  final int requiredAlloys;

  const BlueprintModel({
    required this.id,
    required this.name,
    required this.shipClass,
    required this.laserWeaponStat,
    required this.speedStat,
    required this.totalWeight,
    required this.shieldCapacity,
    required this.maxHealth,
    required this.factionDamageMod,
    required this.requiredCredits,
    required this.requiredAlloys,
  });

  // ─── Static Catalog ────────────────────────────────────────────────────────

  static List<BlueprintModel> get catalog => const [
        BlueprintModel(
          id: 'scout_mk1',
          name: 'Scout MK-I',
          shipClass: ShipClass.fighter,
          laserWeaponStat: 42,
          speedStat: 85,
          totalWeight: 110,
          shieldCapacity: 28,
          maxHealth: 180,
          factionDamageMod: 1.0,
          requiredCredits: 600,
          requiredAlloys: 250,
        ),
        BlueprintModel(
          id: 'destroyer_mk2',
          name: 'Destroyer MK-II',
          shipClass: ShipClass.destroyer,
          laserWeaponStat: 72,
          speedStat: 50,
          totalWeight: 240,
          shieldCapacity: 65,
          maxHealth: 420,
          factionDamageMod: 1.1,
          requiredCredits: 1200,
          requiredAlloys: 600,
        ),
        BlueprintModel(
          id: 'battlecruiser_ares',
          name: 'Battlecruiser Ares',
          shipClass: ShipClass.battlecruiser,
          laserWeaponStat: 115,
          speedStat: 28,
          totalWeight: 420,
          shieldCapacity: 105,
          maxHealth: 720,
          factionDamageMod: 1.2,
          requiredCredits: 2500,
          requiredAlloys: 1400,
        ),
        BlueprintModel(
          id: 'dreadnought_titan',
          name: 'Dreadnought Titan',
          shipClass: ShipClass.dreadnought,
          laserWeaponStat: 165,
          speedStat: 14,
          totalWeight: 620,
          shieldCapacity: 155,
          maxHealth: 1050,
          factionDamageMod: 1.35,
          requiredCredits: 5000,
          requiredAlloys: 3000,
        ),
      ];

  static BlueprintModel get defaultBlueprint => catalog.first;

  // ─── Firestore Serialization ───────────────────────────────────────────────

  factory BlueprintModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? {};
    return BlueprintModel(
      id: doc.id,
      name: d['name'] as String? ?? 'Unknown',
      shipClass: ShipClass.values.firstWhere(
        (c) => c.name == (d['ship_class'] as String? ?? ''),
        orElse: () => ShipClass.fighter,
      ),
      laserWeaponStat: (d['laser_weapon_stat'] as num? ?? 40).toDouble(),
      speedStat: (d['speed_stat'] as num? ?? 50).toDouble(),
      totalWeight: (d['total_weight'] as num? ?? 150).toDouble(),
      shieldCapacity: (d['shield_capacity'] as num? ?? 30).toDouble(),
      maxHealth: (d['max_health'] as num? ?? 200).toDouble(),
      factionDamageMod: (d['faction_damage_mod'] as num? ?? 1.0).toDouble(),
      requiredCredits: d['required_credits'] as int? ?? 0,
      requiredAlloys: d['required_alloys'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'ship_class': shipClass.name,
        'laser_weapon_stat': laserWeaponStat,
        'speed_stat': speedStat,
        'total_weight': totalWeight,
        'shield_capacity': shieldCapacity,
        'max_health': maxHealth,
        'faction_damage_mod': factionDamageMod,
        'required_credits': requiredCredits,
        'required_alloys': requiredAlloys,
      };

  // ─── Helpers ───────────────────────────────────────────────────────────────

  double get normalizedPower =>
      (laserWeaponStat * factionDamageMod + maxHealth * 0.1 + shieldCapacity) /
      100;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlueprintModel && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'BlueprintModel($id: $name)';
}
