import 'package:flutter/material.dart';

import '../../models/ship_blueprint_model.dart';
import '../../services/ship_builder_service.dart';

/// Live-updating stat summary for the active ship blueprint.
class ShipStatCard extends StatelessWidget {
  const ShipStatCard({
    super.key,
    required this.stats,
    required this.blueprint,
  });

  final ShipComputedStats stats;
  final ShipBlueprintModel blueprint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics_outlined, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Ship Statistics',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                _StatusChip(status: blueprint.status),
              ],
            ),
            const SizedBox(height: 16),
            _StatRow(
              label: 'Weight',
              value: '${stats.totalWeight.toStringAsFixed(1)} t',
              icon: Icons.fitness_center,
            ),
            _StatRow(
              label: 'Speed',
              value: '${stats.totalSpeed.toStringAsFixed(1)} u/h',
              icon: Icons.speed,
            ),
            _StatRow(
              label: 'Fuel / Tick',
              value: stats.fuelConsumptionPerTick.toStringAsFixed(1),
              icon: Icons.local_gas_station,
            ),
            _StatRow(
              label: 'Energy Draw',
              value: stats.totalEnergyDraw.toStringAsFixed(1),
              icon: Icons.bolt,
            ),
            _StatRow(
              label: 'Health',
              value:
                  '${blueprint.currentHealth.toStringAsFixed(0)} / ${stats.maxHealth.toStringAsFixed(0)}',
              icon: Icons.favorite,
            ),
            _StatRow(
              label: 'Damage',
              value: stats.totalDamage.toStringAsFixed(0),
              icon: Icons.whatshot,
            ),
            _StatRow(
              label: 'Shields',
              value: stats.totalShieldCapacity.toStringAsFixed(0),
              icon: Icons.shield,
            ),
            if (blueprint.isInRepairCycle && blueprint.repairCycleEndsAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.build, color: Colors.orange, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Repair Cycle until ${blueprint.repairCycleEndsAt!.toLocal()}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final ShipOperationalStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      ShipOperationalStatus.ready => ('Ready', Colors.green),
      ShipOperationalStatus.deployed => ('Deployed', Colors.blue),
      ShipOperationalStatus.repairCycle => ('Repair', Colors.orange),
      ShipOperationalStatus.inTransit => ('In Transit', Colors.purple),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
