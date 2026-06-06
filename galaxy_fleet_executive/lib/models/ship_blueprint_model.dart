import 'package:equatable/equatable.dart';

/// Grid coordinate key format: `"row_col"` (e.g. `"0_2"`).
typedef GridSlotKey = String;

/// A customizable hull with modular slot assignments.
class ShipBlueprintModel extends Equatable {
  const ShipBlueprintModel({
    required this.id,
    required this.name,
    required this.gridLayout,
    required this.totalWeight,
    required this.totalSpeed,
    required this.currentHealth,
    this.maxHealth = 100,
    this.gridRows = 4,
    this.gridCols = 5,
    this.baseHullWeight = 50,
    this.baseHullSpeed = 10,
    this.fuelConsumptionPerTick = 0,
    this.totalEnergyDraw = 0,
    this.repairCycleEndsAt,
    this.status = ShipOperationalStatus.ready,
  });

  final String id;
  final String name;

  /// Slot assignments mapping grid position to equipped component id.
  /// `null` values represent empty slots.
  final Map<GridSlotKey, String?> gridLayout;

  final double totalWeight;
  final double totalSpeed;
  final double currentHealth;
  final double maxHealth;
  final int gridRows;
  final int gridCols;
  final double baseHullWeight;
  final double baseHullSpeed;
  final double fuelConsumptionPerTick;
  final double totalEnergyDraw;

  /// Server-authoritative timestamp when repair cycle completes.
  final DateTime? repairCycleEndsAt;
  final ShipOperationalStatus status;

  bool get isInRepairCycle => status == ShipOperationalStatus.repairCycle;

  bool get isDeployable =>
      status == ShipOperationalStatus.ready && currentHealth > 0;

  ShipBlueprintModel copyWith({
    String? id,
    String? name,
    Map<GridSlotKey, String?>? gridLayout,
    double? totalWeight,
    double? totalSpeed,
    double? currentHealth,
    double? maxHealth,
    int? gridRows,
    int? gridCols,
    double? baseHullWeight,
    double? baseHullSpeed,
    double? fuelConsumptionPerTick,
    double? totalEnergyDraw,
    DateTime? repairCycleEndsAt,
    bool clearRepairCycleEndsAt = false,
    ShipOperationalStatus? status,
  }) {
    return ShipBlueprintModel(
      id: id ?? this.id,
      name: name ?? this.name,
      gridLayout: gridLayout ?? Map.from(this.gridLayout),
      totalWeight: totalWeight ?? this.totalWeight,
      totalSpeed: totalSpeed ?? this.totalSpeed,
      currentHealth: currentHealth ?? this.currentHealth,
      maxHealth: maxHealth ?? this.maxHealth,
      gridRows: gridRows ?? this.gridRows,
      gridCols: gridCols ?? this.gridCols,
      baseHullWeight: baseHullWeight ?? this.baseHullWeight,
      baseHullSpeed: baseHullSpeed ?? this.baseHullSpeed,
      fuelConsumptionPerTick:
          fuelConsumptionPerTick ?? this.fuelConsumptionPerTick,
      totalEnergyDraw: totalEnergyDraw ?? this.totalEnergyDraw,
      repairCycleEndsAt: clearRepairCycleEndsAt
          ? null
          : (repairCycleEndsAt ?? this.repairCycleEndsAt),
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'gridLayout': gridLayout,
        'totalWeight': totalWeight,
        'totalSpeed': totalSpeed,
        'currentHealth': currentHealth,
        'maxHealth': maxHealth,
        'gridRows': gridRows,
        'gridCols': gridCols,
        'baseHullWeight': baseHullWeight,
        'baseHullSpeed': baseHullSpeed,
        'fuelConsumptionPerTick': fuelConsumptionPerTick,
        'totalEnergyDraw': totalEnergyDraw,
        'repairCycleEndsAt': repairCycleEndsAt?.toIso8601String(),
        'status': status.name,
      };

  factory ShipBlueprintModel.fromJson(Map<String, dynamic> json) {
    return ShipBlueprintModel(
      id: json['id'] as String,
      name: json['name'] as String,
      gridLayout: Map<GridSlotKey, String?>.from(
        (json['gridLayout'] as Map).map(
          (key, value) => MapEntry(key as String, value as String?),
        ),
      ),
      totalWeight: (json['totalWeight'] as num).toDouble(),
      totalSpeed: (json['totalSpeed'] as num).toDouble(),
      currentHealth: (json['currentHealth'] as num).toDouble(),
      maxHealth: (json['maxHealth'] as num?)?.toDouble() ?? 100,
      gridRows: json['gridRows'] as int? ?? 4,
      gridCols: json['gridCols'] as int? ?? 5,
      baseHullWeight: (json['baseHullWeight'] as num?)?.toDouble() ?? 50,
      baseHullSpeed: (json['baseHullSpeed'] as num?)?.toDouble() ?? 10,
      fuelConsumptionPerTick:
          (json['fuelConsumptionPerTick'] as num?)?.toDouble() ?? 0,
      totalEnergyDraw: (json['totalEnergyDraw'] as num?)?.toDouble() ?? 0,
      repairCycleEndsAt: json['repairCycleEndsAt'] != null
          ? DateTime.parse(json['repairCycleEndsAt'] as String)
          : null,
      status: ShipOperationalStatus.values.byName(
        (json['status'] as String?) ?? ShipOperationalStatus.ready.name,
      ),
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        gridLayout,
        totalWeight,
        totalSpeed,
        currentHealth,
        maxHealth,
        gridRows,
        gridCols,
        baseHullWeight,
        baseHullSpeed,
        fuelConsumptionPerTick,
        totalEnergyDraw,
        repairCycleEndsAt,
        status,
      ];
}

enum ShipOperationalStatus {
  ready,
  deployed,
  repairCycle,
  inTransit,
}
