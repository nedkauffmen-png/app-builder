import 'package:flutter_test/flutter_test.dart';
import 'package:galaxy_fleet_executive/models/ship_blueprint_model.dart';
import 'package:galaxy_fleet_executive/models/ship_component_model.dart';
import 'package:galaxy_fleet_executive/services/ship_builder_service.dart';

void main() {
  const service = ShipBuilderService();

  final catalog = {
    'engine': const ShipComponentModel(
      id: 'engine',
      name: 'Test Engine',
      type: ShipComponentType.engine,
      weight: 20,
      energyDraw: 10,
      primaryStatBonus: ComponentStatBonus(speed: 40),
    ),
    'weapon': const ShipComponentModel(
      id: 'weapon',
      name: 'Test Weapon',
      type: ShipComponentType.weapon,
      weight: 15,
      energyDraw: 8,
      primaryStatBonus: ComponentStatBonus(damage: 30),
    ),
  };

  test('calculateTotalWeight sums hull and components', () {
    final weight = service.calculateTotalWeight(
      baseHullWeight: 50,
      equippedComponents: catalog.values.toList(),
    );
    expect(weight, 85);
  });

  test('computeStats updates dynamically on layout change', () {
    final layout = service.createEmptyGrid(rows: 2, cols: 2);
    layout['0_0'] = 'engine';

    var blueprint = ShipBlueprintModel(
      id: 'test',
      name: 'Test Ship',
      gridLayout: layout,
      totalWeight: 0,
      totalSpeed: 0,
      currentHealth: 100,
    );

    var stats = service.computeStats(
      blueprint: blueprint,
      componentCatalog: catalog,
    );
    expect(stats.totalWeight, 70);
    expect(stats.totalSpeed, greaterThan(0));

    layout['0_1'] = 'weapon';
    blueprint = blueprint.copyWith(gridLayout: layout);
    stats = service.computeStats(
      blueprint: blueprint,
      componentCatalog: catalog,
    );
    expect(stats.totalWeight, 85);
    expect(stats.totalDamage, 30);
  });

  test('equipComponent returns updated blueprint with recalculated stats', () {
    final layout = service.createEmptyGrid(rows: 2, cols: 2);
    final blueprint = ShipBlueprintModel(
      id: 'test',
      name: 'Test Ship',
      gridLayout: layout,
      totalWeight: 0,
      totalSpeed: 0,
      currentHealth: 100,
    );

    final updated = service.equipComponent(
      blueprint: blueprint,
      componentCatalog: catalog,
      slotKey: '0_0',
      componentId: 'engine',
    );

    expect(updated.gridLayout['0_0'], 'engine');
    expect(updated.totalWeight, greaterThan(0));
    expect(updated.totalSpeed, greaterThan(0));
    expect(updated.fuelConsumptionPerTick, greaterThan(0));
  });
}
