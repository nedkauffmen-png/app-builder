import 'package:equatable/equatable.dart';

/// Server-synchronized player economy used by ship building and warfare systems.
class PlayerResourceModel extends Equatable {
  const PlayerResourceModel({
    required this.playerId,
    this.credits = 0,
    this.fuel = 0,
    this.alloy = 0,
    this.energy = 0,
    this.influencePoints = 0,
    this.lastSyncedAt,
  });

  final String playerId;
  final int credits;
  final int fuel;
  final int alloy;
  final int energy;
  final int influencePoints;

  /// Server-authoritative timestamp of the last resource sync.
  final DateTime? lastSyncedAt;

  bool canAfford(ResourceCost cost) =>
      credits >= cost.credits &&
      fuel >= cost.fuel &&
      alloy >= cost.alloy &&
      energy >= cost.energy;

  PlayerResourceModel copyWith({
    String? playerId,
    int? credits,
    int? fuel,
    int? alloy,
    int? energy,
    int? influencePoints,
    DateTime? lastSyncedAt,
  }) {
    return PlayerResourceModel(
      playerId: playerId ?? this.playerId,
      credits: credits ?? this.credits,
      fuel: fuel ?? this.fuel,
      alloy: alloy ?? this.alloy,
      energy: energy ?? this.energy,
      influencePoints: influencePoints ?? this.influencePoints,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  PlayerResourceModel applyCost(ResourceCost cost) {
    return copyWith(
      credits: credits - cost.credits,
      fuel: fuel - cost.fuel,
      alloy: alloy - cost.alloy,
      energy: energy - cost.energy,
      lastSyncedAt: cost.appliedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'playerId': playerId,
        'credits': credits,
        'fuel': fuel,
        'alloy': alloy,
        'energy': energy,
        'influencePoints': influencePoints,
        'lastSyncedAt': lastSyncedAt?.toIso8601String(),
      };

  factory PlayerResourceModel.fromJson(Map<String, dynamic> json) {
    return PlayerResourceModel(
      playerId: json['playerId'] as String,
      credits: json['credits'] as int? ?? 0,
      fuel: json['fuel'] as int? ?? 0,
      alloy: json['alloy'] as int? ?? 0,
      energy: json['energy'] as int? ?? 0,
      influencePoints: json['influencePoints'] as int? ?? 0,
      lastSyncedAt: json['lastSyncedAt'] != null
          ? DateTime.parse(json['lastSyncedAt'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props =>
      [playerId, credits, fuel, alloy, energy, influencePoints, lastSyncedAt];
}

class ResourceCost extends Equatable {
  const ResourceCost({
    this.credits = 0,
    this.fuel = 0,
    this.alloy = 0,
    this.energy = 0,
    this.appliedAt,
  });

  final int credits;
  final int fuel;
  final int alloy;
  final int energy;
  final DateTime? appliedAt;

  @override
  List<Object?> get props => [credits, fuel, alloy, energy, appliedAt];
}
