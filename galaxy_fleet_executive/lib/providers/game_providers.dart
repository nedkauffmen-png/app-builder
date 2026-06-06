import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/game_seed_data.dart';
import '../models/fleet_deployment_model.dart';
import '../models/player_resource_model.dart';
import '../models/sector_model.dart';
import '../models/ship_blueprint_model.dart';
import '../models/ship_component_model.dart';
import '../services/player_resource_service.dart';
import '../services/sector_control_service.dart';
import '../services/server_time_service.dart';
import '../services/ship_builder_service.dart';

// ── Core services ──────────────────────────────────────────────────────────

final serverTimeServiceProvider = Provider<ServerTimeService>((ref) {
  return LocalServerTimeService();
});

final shipBuilderServiceProvider = Provider<ShipBuilderService>((ref) {
  return const ShipBuilderService();
});

final sectorControlServiceProvider = Provider<SectorControlService>((ref) {
  return SectorControlService(
    serverTime: ref.watch(serverTimeServiceProvider),
  );
});

final playerResourceServiceProvider = Provider<PlayerResourceService>((ref) {
  return PlayerResourceService(
    serverTime: ref.watch(serverTimeServiceProvider),
  );
});

// ── Game state ─────────────────────────────────────────────────────────────

final componentCatalogProvider =
    Provider<Map<String, ShipComponentModel>>((ref) {
  return GameSeedData.componentCatalog;
});

final inventoryProvider = StateProvider<List<String>>((ref) {
  return List.from(GameSeedData.inventoryComponentIds);
});

final playerResourcesProvider =
    StateProvider<PlayerResourceModel>((ref) {
  return PlayerResourceModel(
    playerId: GameSeedData.playerId,
    credits: 12500,
    fuel: 800,
    alloy: 350,
    energy: 500,
    influencePoints: 200,
    lastSyncedAt: ref.read(serverTimeServiceProvider).now,
  );
});

final activeBlueprintProvider =
    StateProvider<ShipBlueprintModel>((ref) {
  return GameSeedData.defaultBlueprint();
});

final sectorsProvider = StateProvider<List<SectorModel>>((ref) {
  return List.from(GameSeedData.sectors);
});

final deploymentsProvider =
    StateProvider<List<FleetDeploymentModel>>((ref) => []);

final selectedSlotProvider = StateProvider<GridSlotKey?>((ref) => null);

// ── Derived computed stats (live updates on layout change) ─────────────────

final computedShipStatsProvider = Provider<ShipComputedStats>((ref) {
  final blueprint = ref.watch(activeBlueprintProvider);
  final catalog = ref.watch(componentCatalogProvider);
  final builder = ref.watch(shipBuilderServiceProvider);
  return builder.computeStats(
    blueprint: blueprint,
    componentCatalog: catalog,
  );
});

// ── Ship builder controller ─────────────────────────────────────────────────

final shipBuilderControllerProvider =
    StateNotifierProvider<ShipBuilderController, ShipBlueprintModel>((ref) {
  return ShipBuilderController(ref);
});

class ShipBuilderController extends StateNotifier<ShipBlueprintModel> {
  ShipBuilderController(this._ref) : super(_ref.read(activeBlueprintProvider));

  final Ref _ref;

  void equipComponent(GridSlotKey slot, String componentId) {
    final builder = _ref.read(shipBuilderServiceProvider);
    final catalog = _ref.read(componentCatalogProvider);
    final resources = _ref.read(playerResourcesProvider);
    final resourceService = _ref.read(playerResourceServiceProvider);

    const installCost = ResourceCost(alloy: 5, energy: 3);
    if (!resources.canAfford(installCost)) return;

    state = builder.equipComponent(
      blueprint: state,
      componentCatalog: catalog,
      slotKey: slot,
      componentId: componentId,
    );
    _ref.read(activeBlueprintProvider.notifier).state = state;
    _ref.read(playerResourcesProvider.notifier).state =
        resourceService.deductComponentInstallCost(
      resources: resources,
      alloyCost: installCost.alloy,
      energyCost: installCost.energy,
    );
  }

  void unequipComponent(GridSlotKey slot) {
    final builder = _ref.read(shipBuilderServiceProvider);
    final catalog = _ref.read(componentCatalogProvider);

    state = builder.unequipComponent(
      blueprint: state,
      componentCatalog: catalog,
      slotKey: slot,
    );
    _ref.read(activeBlueprintProvider.notifier).state = state;
  }

  void selectSlot(GridSlotKey? slot) {
    _ref.read(selectedSlotProvider.notifier).state = slot;
  }
}

// ── Sector warfare controller ───────────────────────────────────────────────

final sectorWarfareControllerProvider =
    StateNotifierProvider<SectorWarfareController, AsyncValue<void>>((ref) {
  return SectorWarfareController(ref);
});

class SectorWarfareController extends StateNotifier<AsyncValue<void>> {
  SectorWarfareController(this._ref) : super(const AsyncValue.data(null));

  final Ref _ref;

  Future<void> deployFleet({
    required String shipBlueprintId,
    required String targetSectorId,
    required String originSectorId,
    double influenceCommitted = 15,
  }) async {
    state = const AsyncValue.loading();
    try {
      final sectorService = _ref.read(sectorControlServiceProvider);
      final resourceService = _ref.read(playerResourceServiceProvider);
      final blueprint = _ref.read(activeBlueprintProvider);
      final sectors = _ref.read(sectorsProvider);
      final resources = _ref.read(playerResourcesProvider);

      if (!blueprint.isDeployable) {
        throw StateError('Ship is not deployable (repair cycle or damaged)');
      }

      final origin = sectors.firstWhere((s) => s.sectorId == originSectorId);
      final target = sectors.firstWhere((s) => s.sectorId == targetSectorId);

      final deployment = sectorService.createDeployment(
        deploymentId: 'dep_${DateTime.now().millisecondsSinceEpoch}',
        shipBlueprintId: shipBlueprintId,
        targetSectorId: targetSectorId,
        factionId: GameSeedData.playerFactionId,
        originSector: origin,
        targetSector: target,
        ship: blueprint,
        influenceCommitted: influenceCommitted,
      );

      final updatedResources = resourceService
          .deductDeploymentFuel(
            resources: resources,
            fuelConsumptionPerTick: blueprint.fuelConsumptionPerTick,
            travelDuration: deployment.arrivesAt.difference(deployment.departedAt),
          )
          .copyWith(
            influencePoints: resources.influencePoints - influenceCommitted.toInt(),
            lastSyncedAt: _ref.read(serverTimeServiceProvider).now,
          );

      _ref.read(playerResourcesProvider.notifier).state = updatedResources;
      _ref.read(deploymentsProvider.notifier).state = [
        ..._ref.read(deploymentsProvider),
        deployment,
      ];

      final updatedBlueprint = blueprint.copyWith(
        status: ShipOperationalStatus.inTransit,
      );
      _ref.read(activeBlueprintProvider.notifier).state = updatedBlueprint;
      _ref.read(shipBuilderControllerProvider.notifier).state = updatedBlueprint;

      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> resolveSectorTick(String sectorId) async {
    state = const AsyncValue.loading();
    try {
      final sectorService = _ref.read(sectorControlServiceProvider);
      final sectors = _ref.read(sectorsProvider);
      final blueprint = _ref.read(activeBlueprintProvider);
      final resources = _ref.read(playerResourcesProvider);

      final sectorIndex = sectors.indexWhere((s) => s.sectorId == sectorId);
      if (sectorIndex < 0) throw StateError('Sector not found');

      final result = await sectorService.resolveBattleTick(
        sector: sectors[sectorIndex],
        factionInfluenceDeltas: {
          GameSeedData.playerFactionId: 12,
          'faction_rival': 8,
        },
        engagedShips: [blueprint],
        playerFactionId: GameSeedData.playerFactionId,
        resourceYieldBase: 100,
      );

      final updatedSectors = List<SectorModel>.from(sectors);
      updatedSectors[sectorIndex] = result.sector;
      _ref.read(sectorsProvider.notifier).state = updatedSectors;

      if (result.resourceYieldEarned > 0) {
        _ref.read(playerResourcesProvider.notifier).state =
            sectorService.applySectorYield(
          resources: resources,
          creditsEarned: result.resourceYieldEarned,
          fuelEarned: (result.resourceYieldEarned * 0.2).round(),
        );
      }

      for (final repair in result.shipsEnteringRepair) {
        final repaired = sectorService.applyRepairCycle(
          ship: blueprint,
          repairEndsAt: repair.repairEndsAt,
        );
        _ref.read(activeBlueprintProvider.notifier).state = repaired;
        _ref.read(shipBuilderControllerProvider.notifier).state = repaired;
      }

      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
