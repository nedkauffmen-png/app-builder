import '../models/player_resource_model.dart';
import 'server_time_service.dart';

/// Manages player resource deductions for ship operations and warfare.
class PlayerResourceService {
  PlayerResourceService({required ServerTimeService serverTime})
      : _serverTime = serverTime;

  final ServerTimeService _serverTime;

  /// Deducts fuel for a deployment based on ship fuel consumption and travel time.
  PlayerResourceModel deductDeploymentFuel({
    required PlayerResourceModel resources,
    required double fuelConsumptionPerTick,
    required Duration travelDuration,
  }) {
    final ticks = travelDuration.inMinutes.clamp(1, 9999);
    final fuelCost = (fuelConsumptionPerTick * ticks).ceil();
    return resources.copyWith(
      fuel: (resources.fuel - fuelCost).clamp(0, resources.fuel),
      lastSyncedAt: _serverTime.now,
    );
  }

  /// Deducts alloy and energy when equipping a new component.
  PlayerResourceModel deductComponentInstallCost({
    required PlayerResourceModel resources,
    required int alloyCost,
    required int energyCost,
  }) {
    return resources.copyWith(
      alloy: resources.alloy - alloyCost,
      energy: resources.energy - energyCost,
      lastSyncedAt: _serverTime.now,
    );
  }

  /// Adds influence points committed to sector warfare.
  PlayerResourceModel commitInfluence({
    required PlayerResourceModel resources,
    required int amount,
  }) {
    if (resources.influencePoints < amount) {
      throw StateError('Insufficient influence points');
    }
    return resources.copyWith(
      influencePoints: resources.influencePoints - amount,
      lastSyncedAt: _serverTime.now,
    );
  }
}
