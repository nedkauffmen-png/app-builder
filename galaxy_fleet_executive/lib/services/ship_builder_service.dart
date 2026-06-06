import '../models/ship_blueprint_model.dart';
import '../models/ship_component_model.dart';

/// Computed ship statistics derived from hull base values and fitted components.
class ShipComputedStats {
  const ShipComputedStats({
    required this.totalWeight,
    required this.totalSpeed,
    required this.fuelConsumptionPerTick,
    required this.totalEnergyDraw,
    required this.maxHealth,
    required this.totalDamage,
    required this.totalShieldCapacity,
  });

  final double totalWeight;
  final double totalSpeed;
  final double fuelConsumptionPerTick;
  final double totalEnergyDraw;
  final double maxHealth;
  final double totalDamage;
  final double totalShieldCapacity;
}

/// Pure business logic for modular ship assembly calculations.
class ShipBuilderService {
  const ShipBuilderService();

  /// Resolves equipped components from the blueprint grid layout.
  List<ShipComponentModel> resolveEquippedComponents({
    required ShipBlueprintModel blueprint,
    required Map<String, ShipComponentModel> componentCatalog,
  }) {
    final equipped = <ShipComponentModel>[];
    for (final componentId in blueprint.gridLayout.values) {
      if (componentId == null) continue;
      final component = componentCatalog[componentId];
      if (component != null) equipped.add(component);
    }
    return equipped;
  }

  /// Dynamically recalculates weight, speed, and fuel whenever layout changes.
  ShipComputedStats computeStats({
    required ShipBlueprintModel blueprint,
    required Map<String, ShipComponentModel> componentCatalog,
  }) {
    final equipped = resolveEquippedComponents(
      blueprint: blueprint,
      componentCatalog: componentCatalog,
    );

    final totalWeight = calculateTotalWeight(
      baseHullWeight: blueprint.baseHullWeight,
      equippedComponents: equipped,
    );

    final totalSpeed = calculateTotalSpeed(
      baseHullSpeed: blueprint.baseHullSpeed,
      equippedComponents: equipped,
      totalWeight: totalWeight,
    );

    final fuelConsumption = calculateFuelConsumption(
      totalWeight: totalWeight,
      totalSpeed: totalSpeed,
      equippedComponents: equipped,
    );

    final totalEnergyDraw = equipped.fold<double>(
      0,
      (sum, c) => sum + c.energyDraw,
    );

    final aggregatedBonus = equipped.fold<ComponentStatBonus>(
      const ComponentStatBonus(),
      (acc, c) => acc + c.primaryStatBonus,
    );

    return ShipComputedStats(
      totalWeight: totalWeight,
      totalSpeed: totalSpeed,
      fuelConsumptionPerTick: fuelConsumption,
      totalEnergyDraw: totalEnergyDraw,
      maxHealth: 100 + aggregatedBonus.healthBonus,
      totalDamage: aggregatedBonus.damage,
      totalShieldCapacity: aggregatedBonus.shieldCapacity,
    );
  }

  /// Applies computed stats back onto the blueprint model.
  ShipBlueprintModel applyComputedStats({
    required ShipBlueprintModel blueprint,
    required ShipComputedStats stats,
  }) {
    return blueprint.copyWith(
      totalWeight: stats.totalWeight,
      totalSpeed: stats.totalSpeed,
      fuelConsumptionPerTick: stats.fuelConsumptionPerTick,
      totalEnergyDraw: stats.totalEnergyDraw,
      maxHealth: stats.maxHealth,
      currentHealth: blueprint.currentHealth.clamp(0, stats.maxHealth),
    );
  }

  double calculateTotalWeight({
    required double baseHullWeight,
    required List<ShipComponentModel> equippedComponents,
  }) {
    final componentWeight = equippedComponents.fold<double>(
      0,
      (sum, c) => sum + c.weight,
    );
    return baseHullWeight + componentWeight;
  }

  double calculateTotalSpeed({
    required double baseHullSpeed,
    required List<ShipComponentModel> equippedComponents,
    required double totalWeight,
  }) {
    final engineBonus = equippedComponents
        .where((c) => c.type == ShipComponentType.engine)
        .fold<double>(0, (sum, c) => sum + c.primaryStatBonus.speed);

    final utilityBonus = equippedComponents
        .where((c) => c.type == ShipComponentType.utility)
        .fold<double>(0, (sum, c) => sum + c.primaryStatBonus.speed);

    // Heavier ships lose speed; engines compensate.
    const weightPenaltyFactor = 0.15;
    final weightPenalty = totalWeight * weightPenaltyFactor;
    final rawSpeed = baseHullSpeed + engineBonus + utilityBonus - weightPenalty;
    return rawSpeed.clamp(1, 200).toDouble();
  }

  double calculateFuelConsumption({
    required double totalWeight,
    required double totalSpeed,
    required List<ShipComponentModel> equippedComponents,
  }) {
    final baseFuel = totalWeight * 0.02;
    final speedFuel = totalSpeed * 0.05;
    final energyFuel = equippedComponents.fold<double>(
      0,
      (sum, c) => sum + c.energyDraw * 0.01,
    );
    return (baseFuel + speedFuel + energyFuel).clamp(0.5, 500).toDouble();
  }

  /// Swaps a component into a grid slot and returns an updated blueprint.
  ShipBlueprintModel equipComponent({
    required ShipBlueprintModel blueprint,
    required Map<String, ShipComponentModel> componentCatalog,
    required GridSlotKey slotKey,
    required String componentId,
  }) {
    final component = componentCatalog[componentId];
    if (component == null) {
      throw ArgumentError('Component $componentId not found in catalog');
    }

    final updatedLayout = Map<GridSlotKey, String?>.from(blueprint.gridLayout);
    updatedLayout[slotKey] = componentId;

    final draft = blueprint.copyWith(gridLayout: updatedLayout);
    final stats = computeStats(
      blueprint: draft,
      componentCatalog: componentCatalog,
    );
    return applyComputedStats(blueprint: draft, stats: stats);
  }

  /// Removes a component from a grid slot.
  ShipBlueprintModel unequipComponent({
    required ShipBlueprintModel blueprint,
    required Map<String, ShipComponentModel> componentCatalog,
    required GridSlotKey slotKey,
  }) {
    final updatedLayout = Map<GridSlotKey, String?>.from(blueprint.gridLayout);
    updatedLayout[slotKey] = null;

    final draft = blueprint.copyWith(gridLayout: updatedLayout);
    final stats = computeStats(
      blueprint: draft,
      componentCatalog: componentCatalog,
    );
    return applyComputedStats(blueprint: draft, stats: stats);
  }

  /// Creates an empty grid layout for a hull of given dimensions.
  Map<GridSlotKey, String?> createEmptyGrid({
    required int rows,
    required int cols,
  }) {
    final layout = <GridSlotKey, String?>{};
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        layout['${r}_$c'] = null;
      }
    }
    return layout;
  }

  static GridSlotKey slotKey(int row, int col) => '${row}_$col';
}
