/// Defines the enemy fleet configuration for a single galaxy sector.
class EnemyFleet {
  final String factionName;
  final double laserWeaponStat;
  final double speedStat;
  final double totalWeight;
  final double shieldCapacity;
  final double maxHealth;
  final double factionDamageMod;

  const EnemyFleet({
    required this.factionName,
    required this.laserWeaponStat,
    required this.speedStat,
    required this.totalWeight,
    required this.shieldCapacity,
    required this.maxHealth,
    required this.factionDamageMod,
  });
}

/// Represents a conquerable sector on the Galaxy Map.
/// Each sector holds an [EnemyFleet] and a loot [resourcePool].
class SectorModel {
  final String sectorId;
  final String name;
  final String description;

  /// 1 (trivial) → 5 (apex-tier threat).
  final int threatLevel;

  /// Grid coordinates for the Galaxy Map renderer.
  final int gridCol;
  final int gridRow;

  final EnemyFleet enemyFleet;

  /// Resources awarded when the player wins.
  final Map<String, int> resourcePool;

  const SectorModel({
    required this.sectorId,
    required this.name,
    required this.description,
    required this.threatLevel,
    required this.gridCol,
    required this.gridRow,
    required this.enemyFleet,
    required this.resourcePool,
  });

  // ─── Static Sector Map ─────────────────────────────────────────────────────

  static List<SectorModel> get galaxyMap => const [
        // ── Tier 1 ─────────────────────────────────────────────────────────
        SectorModel(
          sectorId: 'alpha_1',
          name: 'Sector Alpha',
          description: 'Outer rim patrol routes. Lightly guarded by rogue drones.',
          threatLevel: 1,
          gridCol: 0,
          gridRow: 0,
          enemyFleet: EnemyFleet(
            factionName: 'Rogue Drone Swarm',
            laserWeaponStat: 28,
            speedStat: 70,
            totalWeight: 90,
            shieldCapacity: 18,
            maxHealth: 140,
            factionDamageMod: 0.85,
          ),
          resourcePool: {'credits': 300, 'alloys': 150, 'fuel': 80},
        ),
        SectorModel(
          sectorId: 'kestrel_pass',
          name: 'Kestrel Pass',
          description: 'Abandoned mining corridor repurposed by scavengers.',
          threatLevel: 1,
          gridCol: 1,
          gridRow: 0,
          enemyFleet: EnemyFleet(
            factionName: 'Scavenger Rabble',
            laserWeaponStat: 32,
            speedStat: 55,
            totalWeight: 105,
            shieldCapacity: 22,
            maxHealth: 160,
            factionDamageMod: 0.9,
          ),
          resourcePool: {'credits': 250, 'alloys': 200, 'fuel': 100},
        ),

        // ── Tier 2 ─────────────────────────────────────────────────────────
        SectorModel(
          sectorId: 'beta_grid',
          name: 'Beta Grid',
          description: 'Mid-range contested zone. Reaver shock troops patrol in pairs.',
          threatLevel: 2,
          gridCol: 0,
          gridRow: 1,
          enemyFleet: EnemyFleet(
            factionName: 'Reaver Vanguard',
            laserWeaponStat: 55,
            speedStat: 48,
            totalWeight: 165,
            shieldCapacity: 45,
            maxHealth: 290,
            factionDamageMod: 1.0,
          ),
          resourcePool: {'credits': 500, 'alloys': 280, 'fuel': 150},
        ),
        SectorModel(
          sectorId: 'iron_reach',
          name: 'Iron Reach',
          description: 'Rich in alloy deposits, fiercely guarded by the Syndicate.',
          threatLevel: 2,
          gridCol: 2,
          gridRow: 0,
          enemyFleet: EnemyFleet(
            factionName: 'Crimson Syndicate',
            laserWeaponStat: 62,
            speedStat: 40,
            totalWeight: 185,
            shieldCapacity: 52,
            maxHealth: 320,
            factionDamageMod: 1.05,
          ),
          resourcePool: {'credits': 350, 'alloys': 450, 'fuel': 120},
        ),

        // ── Tier 3 ─────────────────────────────────────────────────────────
        SectorModel(
          sectorId: 'gamma_rift',
          name: 'Gamma Rift',
          description:
              'Unstable space lane patrolled by an Imperial destroyer wing.',
          threatLevel: 3,
          gridCol: 1,
          gridRow: 1,
          enemyFleet: EnemyFleet(
            factionName: 'Imperial Destroyer Wing',
            laserWeaponStat: 88,
            speedStat: 35,
            totalWeight: 290,
            shieldCapacity: 82,
            maxHealth: 510,
            factionDamageMod: 1.05,
          ),
          resourcePool: {'credits': 800, 'alloys': 500, 'fuel': 300},
        ),
        SectorModel(
          sectorId: 'nova_corridor',
          name: 'Nova Corridor',
          description: 'High-traffic trade route controlled by the Steel Syndicate.',
          threatLevel: 3,
          gridCol: 2,
          gridRow: 1,
          enemyFleet: EnemyFleet(
            factionName: 'Steel Syndicate Armada',
            laserWeaponStat: 95,
            speedStat: 30,
            totalWeight: 310,
            shieldCapacity: 90,
            maxHealth: 560,
            factionDamageMod: 1.1,
          ),
          resourcePool: {'credits': 700, 'alloys': 550, 'fuel': 380},
        ),

        // ── Tier 4 ─────────────────────────────────────────────────────────
        SectorModel(
          sectorId: 'delta_bastion',
          name: 'Delta Bastion',
          description:
              'Heavily fortified outpost of the Titan Collective battlecruiser corps.',
          threatLevel: 4,
          gridCol: 0,
          gridRow: 2,
          enemyFleet: EnemyFleet(
            factionName: 'Titan Collective',
            laserWeaponStat: 125,
            speedStat: 24,
            totalWeight: 440,
            shieldCapacity: 125,
            maxHealth: 760,
            factionDamageMod: 1.15,
          ),
          resourcePool: {'credits': 1200, 'alloys': 800, 'fuel': 550},
        ),
        SectorModel(
          sectorId: 'warpgate_seven',
          name: 'Warpgate Seven',
          description: 'Dreadnought escort formation guards this critical jump point.',
          threatLevel: 4,
          gridCol: 1,
          gridRow: 2,
          enemyFleet: EnemyFleet(
            factionName: 'Dreadnought Escort',
            laserWeaponStat: 135,
            speedStat: 20,
            totalWeight: 480,
            shieldCapacity: 135,
            maxHealth: 820,
            factionDamageMod: 1.2,
          ),
          resourcePool: {'credits': 1000, 'alloys': 900, 'fuel': 700},
        ),

        // ── Tier 5 ─────────────────────────────────────────────────────────
        SectorModel(
          sectorId: 'omega_nexus',
          name: 'Omega Nexus',
          description:
              'The final frontier. An apex-threat sovereign fleet commands this sector.',
          threatLevel: 5,
          gridCol: 2,
          gridRow: 2,
          enemyFleet: EnemyFleet(
            factionName: 'Sovereign Apex Fleet',
            laserWeaponStat: 175,
            speedStat: 18,
            totalWeight: 600,
            shieldCapacity: 185,
            maxHealth: 1150,
            factionDamageMod: 1.3,
          ),
          resourcePool: {'credits': 2500, 'alloys': 1800, 'fuel': 1200},
        ),
      ];

  // ─── Helpers ───────────────────────────────────────────────────────────────

  int get totalLoot =>
      (resourcePool['credits'] ?? 0) +
      (resourcePool['alloys'] ?? 0) +
      (resourcePool['fuel'] ?? 0);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SectorModel && sectorId == other.sectorId;

  @override
  int get hashCode => sectorId.hashCode;

  @override
  String toString() =>
      'SectorModel($sectorId: $name, threat: $threatLevel)';
}
