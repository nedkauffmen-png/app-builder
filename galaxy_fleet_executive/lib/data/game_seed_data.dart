import '../models/sector_model.dart';
import '../models/ship_blueprint_model.dart';
import '../models/ship_component_model.dart';
import '../services/ship_builder_service.dart';

/// Static seed catalog for development and UI demos.
class GameSeedData {
  static const playerFactionId = 'faction_player';
  static const playerId = 'player_001';

  static final componentCatalog = <String, ShipComponentModel>{
    'wpn_laser_mk1': const ShipComponentModel(
      id: 'wpn_laser_mk1',
      name: 'Pulse Laser Mk I',
      type: ShipComponentType.weapon,
      weight: 12,
      energyDraw: 8,
      primaryStatBonus: ComponentStatBonus(damage: 25),
      rarity: ComponentRarity.common,
    ),
    'wpn_plasma_mk2': const ShipComponentModel(
      id: 'wpn_plasma_mk2',
      name: 'Plasma Cannon Mk II',
      type: ShipComponentType.weapon,
      weight: 22,
      energyDraw: 15,
      primaryStatBonus: ComponentStatBonus(damage: 55),
      rarity: ComponentRarity.rare,
    ),
    'shd_deflector_a': const ShipComponentModel(
      id: 'shd_deflector_a',
      name: 'Deflector Array A',
      type: ShipComponentType.shield,
      weight: 18,
      energyDraw: 10,
      primaryStatBonus: ComponentStatBonus(shieldCapacity: 40, healthBonus: 15),
      rarity: ComponentRarity.uncommon,
    ),
    'eng_ion_drive': const ShipComponentModel(
      id: 'eng_ion_drive',
      name: 'Ion Drive Engine',
      type: ShipComponentType.engine,
      weight: 20,
      energyDraw: 12,
      primaryStatBonus: ComponentStatBonus(speed: 35),
      rarity: ComponentRarity.uncommon,
    ),
    'eng_warp_coil': const ShipComponentModel(
      id: 'eng_warp_coil',
      name: 'Warp Coil Engine',
      type: ShipComponentType.engine,
      weight: 28,
      energyDraw: 20,
      primaryStatBonus: ComponentStatBonus(speed: 60),
      rarity: ComponentRarity.epic,
    ),
    'utl_scanner': const ShipComponentModel(
      id: 'utl_scanner',
      name: 'Deep Space Scanner',
      type: ShipComponentType.utility,
      weight: 8,
      energyDraw: 5,
      primaryStatBonus: ComponentStatBonus(utilityRating: 20, speed: 5),
      rarity: ComponentRarity.common,
    ),
    'utl_repair_drone': const ShipComponentModel(
      id: 'utl_repair_drone',
      name: 'Repair Drone Bay',
      type: ShipComponentType.utility,
      weight: 14,
      energyDraw: 6,
      primaryStatBonus: ComponentStatBonus(healthBonus: 30, utilityRating: 10),
      rarity: ComponentRarity.rare,
    ),
  };

  static final inventoryComponentIds = [
    'wpn_laser_mk1',
    'wpn_plasma_mk2',
    'shd_deflector_a',
    'eng_ion_drive',
    'eng_warp_coil',
    'utl_scanner',
    'utl_repair_drone',
  ];

  static ShipBlueprintModel defaultBlueprint() {
    const builder = ShipBuilderService();
    final layout = builder.createEmptyGrid(rows: 4, cols: 5);
    layout[ShipBuilderService.slotKey(0, 0)] = 'wpn_laser_mk1';
    layout[ShipBuilderService.slotKey(1, 1)] = 'shd_deflector_a';
    layout[ShipBuilderService.slotKey(2, 2)] = 'eng_ion_drive';

    final blueprint = ShipBlueprintModel(
      id: 'ship_001',
      name: 'Vanguard Cruiser',
      gridLayout: layout,
      totalWeight: 0,
      totalSpeed: 0,
      currentHealth: 100,
      gridRows: 4,
      gridCols: 5,
    );

    return builder.applyComputedStats(
      blueprint: blueprint,
      stats: builder.computeStats(
        blueprint: blueprint,
        componentCatalog: componentCatalog,
      ),
    );
  }

  static final sectors = <SectorModel>[
    SectorModel(
      sectorId: 'sec_core',
      name: 'Nexus Prime',
      coordinates: const SectorCoordinates(x: 0, y: 0),
      controllingFaction: playerFactionId,
      resourceYieldMultiplier: 1.5,
      influenceMap: {playerFactionId: 120, 'faction_rival': 30},
    ),
    SectorModel(
      sectorId: 'sec_rim_alpha',
      name: 'Rim Alpha',
      coordinates: const SectorCoordinates(x: 3, y: 1),
      controllingFaction: 'faction_rival',
      resourceYieldMultiplier: 1.2,
      influenceMap: {'faction_rival': 95, playerFactionId: 45},
    ),
    SectorModel(
      sectorId: 'sec_nebula_7',
      name: 'Nebula VII',
      coordinates: const SectorCoordinates(x: -2, y: 3),
      controllingFaction: 'faction_neutral',
      resourceYieldMultiplier: 2.0,
      influenceMap: {'faction_neutral': 60, playerFactionId: 40, 'faction_rival': 35},
    ),
    SectorModel(
      sectorId: 'sec_forge',
      name: 'Forge Belt',
      coordinates: const SectorCoordinates(x: 2, y: -2),
      controllingFaction: playerFactionId,
      resourceYieldMultiplier: 1.8,
      influenceMap: {playerFactionId: 110, 'faction_rival': 20},
    ),
    SectorModel(
      sectorId: 'sec_void_gate',
      name: 'Void Gate',
      coordinates: const SectorCoordinates(x: -3, y: -1),
      controllingFaction: 'faction_rival',
      resourceYieldMultiplier: 2.5,
      influenceMap: {'faction_rival': 130, playerFactionId: 55},
      isBattleActive: true,
    ),
    SectorModel(
      sectorId: 'sec_haven',
      name: 'Sanctuary Haven',
      coordinates: const SectorCoordinates(x: 1, y: 4),
      controllingFaction: 'faction_neutral',
      resourceYieldMultiplier: 1.0,
      influenceMap: {'faction_neutral': 80},
    ),
  ];

  static const factionColors = <String, int>{
    playerFactionId: 0xFF4FC3F7,
    'faction_rival': 0xFFEF5350,
    'faction_neutral': 0xFF9E9E9E,
  };

  static const factionLabels = <String, String>{
    playerFactionId: 'Terran Federation',
    'faction_rival': 'Void Dominion',
    'faction_neutral': 'Unclaimed',
  };
}
