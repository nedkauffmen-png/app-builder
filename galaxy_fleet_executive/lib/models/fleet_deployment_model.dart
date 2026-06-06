import 'package:equatable/equatable.dart';

/// Tracks a fleet en route to a sector using server-authoritative travel time.
class FleetDeploymentModel extends Equatable {
  const FleetDeploymentModel({
    required this.deploymentId,
    required this.shipBlueprintId,
    required this.targetSectorId,
    required this.factionId,
    required this.departedAt,
    required this.arrivesAt,
    this.influenceCommitted = 0,
    this.status = DeploymentStatus.inTransit,
  });

  final String deploymentId;
  final String shipBlueprintId;
  final String targetSectorId;
  final String factionId;
  final DateTime departedAt;
  final DateTime arrivesAt;
  final double influenceCommitted;
  final DeploymentStatus status;

  Duration remainingDuration(DateTime serverNow) {
    if (serverNow.isAfter(arrivesAt)) return Duration.zero;
    return arrivesAt.difference(serverNow);
  }

  bool hasArrived(DateTime serverNow) => !serverNow.isBefore(arrivesAt);

  FleetDeploymentModel copyWith({
    String? deploymentId,
    String? shipBlueprintId,
    String? targetSectorId,
    String? factionId,
    DateTime? departedAt,
    DateTime? arrivesAt,
    double? influenceCommitted,
    DeploymentStatus? status,
  }) {
    return FleetDeploymentModel(
      deploymentId: deploymentId ?? this.deploymentId,
      shipBlueprintId: shipBlueprintId ?? this.shipBlueprintId,
      targetSectorId: targetSectorId ?? this.targetSectorId,
      factionId: factionId ?? this.factionId,
      departedAt: departedAt ?? this.departedAt,
      arrivesAt: arrivesAt ?? this.arrivesAt,
      influenceCommitted: influenceCommitted ?? this.influenceCommitted,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
        deploymentId,
        shipBlueprintId,
        targetSectorId,
        factionId,
        departedAt,
        arrivesAt,
        influenceCommitted,
        status,
      ];
}

enum DeploymentStatus { inTransit, arrived, recalled }
