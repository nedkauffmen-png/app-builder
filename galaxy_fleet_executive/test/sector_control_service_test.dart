import 'package:flutter_test/flutter_test.dart';
import 'package:galaxy_fleet_executive/models/fleet_deployment_model.dart';
import 'package:galaxy_fleet_executive/models/sector_model.dart';
import 'package:galaxy_fleet_executive/models/ship_blueprint_model.dart';
import 'package:galaxy_fleet_executive/services/sector_control_service.dart';
import 'package:galaxy_fleet_executive/services/server_time_service.dart';

void main() {
  late LocalServerTimeService serverTime;
  late SectorControlService service;

  setUp(() {
    serverTime = LocalServerTimeService();
    service = SectorControlService(serverTime: serverTime);
  });

  test('resolveBattleTick assigns repair cycle instead of destroying ships', () async {
    final sector = SectorModel(
      sectorId: 'sec_test',
      coordinates: const SectorCoordinates(x: 1, y: 1),
      controllingFaction: 'faction_a',
      resourceYieldMultiplier: 1.5,
      influenceMap: {'faction_a': 50, 'faction_b': 120},
    );

    const ship = ShipBlueprintModel(
      id: 'ship_1',
      name: 'Test Cruiser',
      gridLayout: {},
      totalWeight: 100,
      totalSpeed: 20,
      currentHealth: 80,
      status: ShipOperationalStatus.deployed,
    );

    final result = await service.resolveBattleTick(
      sector: sector,
      factionInfluenceDeltas: {'faction_b': 10},
      engagedShips: [ship],
      playerFactionId: 'faction_a',
      resourceYieldBase: 100,
    );

    expect(result.controlChanged, isTrue);
    expect(result.newController, 'faction_b');
    expect(result.shipsEnteringRepair, isNotEmpty);
    expect(result.shipsEnteringRepair.first.shipBlueprintId, 'ship_1');
    expect(result.shipsEnteringRepair.first.healthAfterRepair, greaterThan(0));
  });

  test('applyRepairCycle sets repair status with server timestamp', () {
    const ship = ShipBlueprintModel(
      id: 'ship_1',
      name: 'Test Cruiser',
      gridLayout: {},
      totalWeight: 100,
      totalSpeed: 20,
      currentHealth: 10,
      maxHealth: 100,
    );

    final repairEnds = serverTime.now.add(const Duration(minutes: 30));
    final repaired = service.applyRepairCycle(
      ship: ship,
      repairEndsAt: repairEnds,
    );

    expect(repaired.status, ShipOperationalStatus.repairCycle);
    expect(repaired.repairCycleEndsAt, repairEnds);
    expect(repaired.currentHealth, 25); // 25% of max health
  });

  test('createDeployment uses ship speed for travel duration', () {
    const origin = SectorModel(
      sectorId: 'origin',
      coordinates: SectorCoordinates(x: 0, y: 0),
      controllingFaction: 'faction_a',
      resourceYieldMultiplier: 1,
      influenceMap: {},
    );
    const target = SectorModel(
      sectorId: 'target',
      coordinates: SectorCoordinates(x: 3, y: 4),
      controllingFaction: 'faction_b',
      resourceYieldMultiplier: 1,
      influenceMap: {},
    );
    const ship = ShipBlueprintModel(
      id: 'ship_1',
      name: 'Fast Ship',
      gridLayout: {},
      totalWeight: 80,
      totalSpeed: 50,
      currentHealth: 100,
    );

    final deployment = service.createDeployment(
      deploymentId: 'dep_1',
      shipBlueprintId: 'ship_1',
      targetSectorId: 'target',
      factionId: 'faction_a',
      originSector: origin,
      targetSector: target,
      ship: ship,
    );

    expect(deployment.arrivesAt.isAfter(deployment.departedAt), isTrue);
    expect(deployment.status, DeploymentStatus.inTransit);
  });
}
