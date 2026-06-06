import '../models/fleet_deployment_model.dart';
import '../models/player_resource_model.dart';
import '../models/sector_model.dart';
import '../models/ship_blueprint_model.dart';
import 'server_time_service.dart';

/// Outcome of a single asynchronous warfare tick resolution.
class SectorTickResult {
  const SectorTickResult({
    required this.sector,
    required this.previousController,
    required this.newController,
    required this.controlChanged,
    required this.shipsEnteringRepair,
    required this.resourceYieldEarned,
    required this.resolvedAt,
  });

  final SectorModel sector;
  final String previousController;
  final String newController;
  final bool controlChanged;
  final List<ShipRepairAssignment> shipsEnteringRepair;
  final int resourceYieldEarned;
  final DateTime resolvedAt;
}

/// Ship assigned to repair cycle instead of permanent destruction.
class ShipRepairAssignment {
  const ShipRepairAssignment({
    required this.shipBlueprintId,
    required this.repairEndsAt,
    required this.healthAfterRepair,
  });

  final String shipBlueprintId;
  final DateTime repairEndsAt;
  final double healthAfterRepair;
}

/// Configuration for asynchronous sector warfare ticks.
class WarfareConfig {
  const WarfareConfig({
    this.tickInterval = const Duration(minutes: 5),
    this.influenceToControlThreshold = 100,
    this.repairCycleDuration = const Duration(minutes: 30),
    this.defeatedHealthPercent = 0.25,
    this.travelSpeedMultiplier = 1.0,
  });

  final Duration tickInterval;
  final double influenceToControlThreshold;
  final Duration repairCycleDuration;
  final double defeatedHealthPercent;
  final double travelSpeedMultiplier;
}

/// Asynchronous battle resolution and territory control logic.
class SectorControlService {
  SectorControlService({
    required ServerTimeService serverTime,
    this.config = const WarfareConfig(),
  }) : _serverTime = serverTime;

  final ServerTimeService _serverTime;
  final WarfareConfig config;

  /// Resolves territory ownership for a sector during a server data tick.
  ///
  /// Compares opposing faction influence points and awards control to the
  /// leading faction when the threshold is met. Defeated ships enter a
  /// [ShipOperationalStatus.repairCycle] instead of being destroyed.
  Future<SectorTickResult> resolveBattleTick({
    required SectorModel sector,
    required Map<String, double> factionInfluenceDeltas,
    required List<ShipBlueprintModel> engagedShips,
    required String playerFactionId,
    required double resourceYieldBase,
  }) async {
    // Simulate async server round-trip.
    await Future<void>.delayed(const Duration(milliseconds: 100));

    final resolvedAt = _serverTime.now;
    final updatedInfluence = Map<String, double>.from(sector.influenceMap);

    for (final entry in factionInfluenceDeltas.entries) {
      updatedInfluence[entry.key] =
          (updatedInfluence[entry.key] ?? 0) + entry.value;
    }

    // Decay non-leading factions slightly each tick to prevent stalemates.
    final leader = _findLeadingFaction(updatedInfluence);
    for (final faction in updatedInfluence.keys.toList()) {
      if (faction != leader) {
        updatedInfluence[faction] =
            (updatedInfluence[faction]! * 0.95).clamp(0, double.infinity);
      }
    }

    final previousController = sector.controllingFaction;
    final newController = _determineController(
      currentController: previousController,
      influenceMap: updatedInfluence,
    );

    final controlChanged = newController != previousController;
    final shipsEnteringRepair = <ShipRepairAssignment>[];

    if (controlChanged) {
      for (final ship in engagedShips) {
        if (ship.status == ShipOperationalStatus.deployed) {
          shipsEnteringRepair.add(
            _assignRepairCycle(ship: ship, resolvedAt: resolvedAt),
          );
        }
      }
    }

    final isPlayerController = newController == playerFactionId;
    final resourceYieldEarned = isPlayerController
        ? (resourceYieldBase * sector.resourceYieldMultiplier).round()
        : 0;

    final updatedSector = sector.copyWith(
      controllingFaction: newController,
      influenceMap: updatedInfluence,
      lastTickResolvedAt: resolvedAt,
      isBattleActive: false,
      clearActiveBattleEndsAt: true,
    );

    return SectorTickResult(
      sector: updatedSector,
      previousController: previousController,
      newController: newController,
      controlChanged: controlChanged,
      shipsEnteringRepair: shipsEnteringRepair,
      resourceYieldEarned: resourceYieldEarned,
      resolvedAt: resolvedAt,
    );
  }

  /// Starts an asynchronous battle window for a sector.
  SectorModel beginBattle({
    required SectorModel sector,
    required String attackingFactionId,
    required double influenceCommitted,
  }) {
    final updatedInfluence = Map<String, double>.from(sector.influenceMap);
    updatedInfluence[attackingFactionId] =
        (updatedInfluence[attackingFactionId] ?? 0) + influenceCommitted;

    return sector.copyWith(
      influenceMap: updatedInfluence,
      isBattleActive: true,
      activeBattleEndsAt: _serverTime.now.add(config.tickInterval),
    );
  }

  /// Calculates server-authoritative fleet travel arrival time.
  FleetDeploymentModel createDeployment({
    required String deploymentId,
    required String shipBlueprintId,
    required String targetSectorId,
    required String factionId,
    required SectorModel originSector,
    required SectorModel targetSector,
    required ShipBlueprintModel ship,
    double influenceCommitted = 10,
  }) {
    final departedAt = _serverTime.now;
    final distance = _distanceBetween(originSector, targetSector);
    final travelHours = distance / (ship.totalSpeed * config.travelSpeedMultiplier);
    final travelDuration = Duration(
      minutes: (travelHours * 60).ceil().clamp(1, 9999),
    );

    return FleetDeploymentModel(
      deploymentId: deploymentId,
      shipBlueprintId: shipBlueprintId,
      targetSectorId: targetSectorId,
      factionId: factionId,
      departedAt: departedAt,
      arrivesAt: departedAt.add(travelDuration),
      influenceCommitted: influenceCommitted,
    );
  }

  /// Applies resource yield from controlled sectors to player resources.
  PlayerResourceModel applySectorYield({
    required PlayerResourceModel resources,
    required int creditsEarned,
    required int fuelEarned,
  }) {
    return resources.copyWith(
      credits: resources.credits + creditsEarned,
      fuel: resources.fuel + fuelEarned,
      lastSyncedAt: _serverTime.now,
    );
  }

  /// Transitions defeated ships into repair cycle status.
  ShipBlueprintModel applyRepairCycle({
    required ShipBlueprintModel ship,
    required DateTime repairEndsAt,
  }) {
    final restoredHealth = ship.maxHealth * config.defeatedHealthPercent;
    return ship.copyWith(
      status: ShipOperationalStatus.repairCycle,
      currentHealth: restoredHealth,
      repairCycleEndsAt: repairEndsAt,
    );
  }

  /// Completes repair if server time has passed the repair deadline.
  ShipBlueprintModel? tryCompleteRepair(ShipBlueprintModel ship) {
    if (ship.status != ShipOperationalStatus.repairCycle) return null;
    if (ship.repairCycleEndsAt == null) return null;
    if (_serverTime.now.isBefore(ship.repairCycleEndsAt!)) return null;

    return ship.copyWith(
      status: ShipOperationalStatus.ready,
      currentHealth: ship.maxHealth,
      clearRepairCycleEndsAt: true,
    );
  }

  ShipRepairAssignment _assignRepairCycle({
    required ShipBlueprintModel ship,
    required DateTime resolvedAt,
  }) {
    final repairEndsAt = resolvedAt.add(config.repairCycleDuration);
    return ShipRepairAssignment(
      shipBlueprintId: ship.id,
      repairEndsAt: repairEndsAt,
      healthAfterRepair: ship.maxHealth * config.defeatedHealthPercent,
    );
  }

  String _determineController({
    required String currentController,
    required Map<String, double> influenceMap,
  }) {
    if (influenceMap.isEmpty) return currentController;

    final leader = _findLeadingFaction(influenceMap);
    if (leader == null) return currentController;

    final leaderInfluence = influenceMap[leader] ?? 0;
    if (leaderInfluence >= config.influenceToControlThreshold) {
      return leader;
    }
    return currentController;
  }

  String? _findLeadingFaction(Map<String, double> influenceMap) {
    if (influenceMap.isEmpty) return null;
    return influenceMap.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
  }

  double _distanceBetween(SectorModel a, SectorModel b) {
    final dx = a.coordinates.x - b.coordinates.x;
    final dy = a.coordinates.y - b.coordinates.y;
    return (dx * dx + dy * dy).abs().clamp(1, 1000);
  }
}
