import 'package:equatable/equatable.dart';

/// A tactical map node representing contested galactic territory.
class SectorModel extends Equatable {
  const SectorModel({
    required this.sectorId,
    required this.coordinates,
    required this.controllingFaction,
    required this.resourceYieldMultiplier,
    required this.influenceMap,
    this.name,
    this.lastTickResolvedAt,
    this.activeBattleEndsAt,
    this.isBattleActive = false,
  });

  final String sectorId;
  final SectorCoordinates coordinates;
  final String controllingFaction;
  final double resourceYieldMultiplier;

  /// Faction id → accumulated influence points in this sector.
  final Map<String, double> influenceMap;
  final String? name;

  /// Server-authoritative timestamp of the last warfare tick resolution.
  final DateTime? lastTickResolvedAt;

  /// When the current asynchronous battle window closes.
  final DateTime? activeBattleEndsAt;
  final bool isBattleActive;

  double influenceFor(String factionId) => influenceMap[factionId] ?? 0;

  String? get leadingFaction {
    if (influenceMap.isEmpty) return null;
    return influenceMap.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
  }

  SectorModel copyWith({
    String? sectorId,
    SectorCoordinates? coordinates,
    String? controllingFaction,
    double? resourceYieldMultiplier,
    Map<String, double>? influenceMap,
    String? name,
    DateTime? lastTickResolvedAt,
    DateTime? activeBattleEndsAt,
    bool clearActiveBattleEndsAt = false,
    bool? isBattleActive,
  }) {
    return SectorModel(
      sectorId: sectorId ?? this.sectorId,
      coordinates: coordinates ?? this.coordinates,
      controllingFaction: controllingFaction ?? this.controllingFaction,
      resourceYieldMultiplier:
          resourceYieldMultiplier ?? this.resourceYieldMultiplier,
      influenceMap: influenceMap ?? Map.from(this.influenceMap),
      name: name ?? this.name,
      lastTickResolvedAt: lastTickResolvedAt ?? this.lastTickResolvedAt,
      activeBattleEndsAt: clearActiveBattleEndsAt
          ? null
          : (activeBattleEndsAt ?? this.activeBattleEndsAt),
      isBattleActive: isBattleActive ?? this.isBattleActive,
    );
  }

  Map<String, dynamic> toJson() => {
        'sectorId': sectorId,
        'coordinates': coordinates.toJson(),
        'controllingFaction': controllingFaction,
        'resourceYieldMultiplier': resourceYieldMultiplier,
        'influenceMap': influenceMap,
        'name': name,
        'lastTickResolvedAt': lastTickResolvedAt?.toIso8601String(),
        'activeBattleEndsAt': activeBattleEndsAt?.toIso8601String(),
        'isBattleActive': isBattleActive,
      };

  factory SectorModel.fromJson(Map<String, dynamic> json) {
    return SectorModel(
      sectorId: json['sectorId'] as String,
      coordinates: SectorCoordinates.fromJson(
        json['coordinates'] as Map<String, dynamic>,
      ),
      controllingFaction: json['controllingFaction'] as String,
      resourceYieldMultiplier:
          (json['resourceYieldMultiplier'] as num).toDouble(),
      influenceMap: Map<String, double>.from(
        (json['influenceMap'] as Map).map(
          (key, value) => MapEntry(key as String, (value as num).toDouble()),
        ),
      ),
      name: json['name'] as String?,
      lastTickResolvedAt: json['lastTickResolvedAt'] != null
          ? DateTime.parse(json['lastTickResolvedAt'] as String)
          : null,
      activeBattleEndsAt: json['activeBattleEndsAt'] != null
          ? DateTime.parse(json['activeBattleEndsAt'] as String)
          : null,
      isBattleActive: json['isBattleActive'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
        sectorId,
        coordinates,
        controllingFaction,
        resourceYieldMultiplier,
        influenceMap,
        name,
        lastTickResolvedAt,
        activeBattleEndsAt,
        isBattleActive,
      ];
}

class SectorCoordinates extends Equatable {
  const SectorCoordinates({required this.x, required this.y});

  final double x;
  final double y;

  Map<String, dynamic> toJson() => {'x': x, 'y': y};

  factory SectorCoordinates.fromJson(Map<String, dynamic> json) {
    return SectorCoordinates(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
    );
  }

  @override
  List<Object?> get props => [x, y];
}
