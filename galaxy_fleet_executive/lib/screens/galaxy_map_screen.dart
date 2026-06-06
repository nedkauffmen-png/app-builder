import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/game_seed_data.dart';
import '../models/fleet_deployment_model.dart';
import '../models/sector_model.dart';
import '../models/ship_blueprint_model.dart';
import '../providers/game_providers.dart';
import 'widgets/resource_bar.dart';
import 'widgets/sector_node_widget.dart';

/// Tactical node-based galaxy map with faction control and fleet deployment.
class GalaxyMapScreen extends ConsumerStatefulWidget {
  const GalaxyMapScreen({super.key});

  @override
  ConsumerState<GalaxyMapScreen> createState() => _GalaxyMapScreenState();
}

class _GalaxyMapScreenState extends ConsumerState<GalaxyMapScreen> {
  String? _selectedSectorId;

  @override
  Widget build(BuildContext context) {
    final sectors = ref.watch(sectorsProvider);
    final warfareState = ref.watch(sectorWarfareControllerProvider);
    final blueprint = ref.watch(activeBlueprintProvider);
    final deployments = ref.watch(deploymentsProvider);
    final serverTime = ref.watch(serverTimeServiceProvider).now;

    final selectedSector = _selectedSectorId != null
        ? sectors.cast<SectorModel?>().firstWhere(
              (s) => s?.sectorId == _selectedSectorId,
              orElse: () => null,
            )
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Galaxy Map'),
        actions: [
          if (warfareState.isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: ResourceBar(),
          ),
          Expanded(
            child: Stack(
              children: [
                // Starfield background
                Container(
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 1.2,
                      colors: [Color(0xFF1A1A2E), Color(0xFF0F0F1A)],
                    ),
                  ),
                ),
                // Sector nodes
                LayoutBuilder(
                  builder: (context, constraints) {
                    final centerX = constraints.maxWidth / 2;
                    final centerY = constraints.maxHeight / 2;
                    const scale = 55.0;

                    return Stack(
                      children: [
                        // Connection lines
                        CustomPaint(
                          size: Size(constraints.maxWidth, constraints.maxHeight),
                          painter: _SectorConnectionPainter(
                            sectors: sectors,
                            centerX: centerX,
                            centerY: centerY,
                            scale: scale,
                          ),
                        ),
                        // Nodes
                        ...sectors.map((sector) {
                          final x = centerX + sector.coordinates.x * scale;
                          final y = centerY + sector.coordinates.y * scale;

                          return Positioned(
                            left: x - 30,
                            top: y - 30,
                            child: SectorNodeWidget(
                              sector: sector,
                              isSelected: _selectedSectorId == sector.sectorId,
                              onTap: () => setState(
                                () => _selectedSectorId = sector.sectorId,
                              ),
                            ),
                          );
                        }),
                      ],
                    );
                  },
                ),
                // Faction legend
                Positioned(
                  top: 8,
                  left: 8,
                  child: _FactionLegend(),
                ),
              ],
            ),
          ),
          if (selectedSector != null)
            _SectorActionPanel(
              sector: selectedSector,
              blueprint: blueprint,
              deployments: deployments,
              serverNow: serverTime,
              isLoading: warfareState.isLoading,
              onDeploy: () => _deployFleet(selectedSector),
              onResolveTick: () => _resolveTick(selectedSector.sectorId),
            ),
        ],
      ),
    );
  }

  Future<void> _deployFleet(SectorModel target) async {
    final origin = ref.read(sectorsProvider).firstWhere(
          (s) => s.controllingFaction == GameSeedData.playerFactionId,
        );

    await ref.read(sectorWarfareControllerProvider.notifier).deployFleet(
          shipBlueprintId: ref.read(activeBlueprintProvider).id,
          targetSectorId: target.sectorId,
          originSectorId: origin.sectorId,
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fleet deployed to ${target.name ?? target.sectorId}'),
          backgroundColor: Colors.green.shade800,
        ),
      );
    }
  }

  Future<void> _resolveTick(String sectorId) async {
    await ref.read(sectorWarfareControllerProvider.notifier).resolveSectorTick(
          sectorId,
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sector warfare tick resolved'),
        ),
      );
    }
  }
}

class _FactionLegend extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black.withValues(alpha: 0.6),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: GameSeedData.factionLabels.entries.map((entry) {
            final color = Color(
              GameSeedData.factionColors[entry.key] ?? 0xFF9E9E9E,
            );
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    entry.value,
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _SectorActionPanel extends StatelessWidget {
  const _SectorActionPanel({
    required this.sector,
    required this.blueprint,
    required this.deployments,
    required this.serverNow,
    required this.isLoading,
    required this.onDeploy,
    required this.onResolveTick,
  });

  final SectorModel sector;
  final ShipBlueprintModel blueprint;
  final List<FleetDeploymentModel> deployments;
  final DateTime serverNow;
  final bool isLoading;
  final VoidCallback onDeploy;
  final VoidCallback onResolveTick;

  @override
  Widget build(BuildContext context) {
    final factionLabel =
        GameSeedData.factionLabels[sector.controllingFaction] ?? 'Unknown';
    final activeDeployments = deployments.where(
      (d) => d.targetSectorId == sector.sectorId,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            sector.name ?? sector.sectorId,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Controlled by $factionLabel · Yield ×${sector.resourceYieldMultiplier}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (sector.isBattleActive)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  const Icon(Icons.local_fire_department, color: Colors.red, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'Battle active',
                    style: TextStyle(color: Colors.red.shade300, fontSize: 12),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Influence: ${sector.influenceMap.entries.map((e) => '${GameSeedData.factionLabels[e.key] ?? e.key}: ${e.value.toStringAsFixed(0)}').join(' · ')}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (activeDeployments.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...activeDeployments.map((d) {
              final remaining = d.remainingDuration(serverNow);
              return Text(
                'Fleet ETA: ${remaining.inMinutes}m ${remaining.inSeconds % 60}s',
                style: const TextStyle(fontSize: 12, color: Colors.cyan),
              );
            }),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: isLoading || !blueprint.isDeployable ? null : onDeploy,
                  icon: const Icon(Icons.rocket_launch),
                  label: const Text('Deploy Fleet'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: isLoading ? null : onResolveTick,
                  icon: const Icon(Icons.sync),
                  label: const Text('Resolve Tick'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectorConnectionPainter extends CustomPainter {
  _SectorConnectionPainter({
    required this.sectors,
    required this.centerX,
    required this.centerY,
    required this.scale,
  });

  final List<SectorModel> sectors;
  final double centerX;
  final double centerY;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;

    final core = sectors.cast<SectorModel?>().firstWhere(
          (s) => s?.sectorId == 'sec_core',
          orElse: () => sectors.first,
        );

    if (core == null) return;

    final coreX = centerX + core.coordinates.x * scale;
    final coreY = centerY + core.coordinates.y * scale;

    for (final sector in sectors) {
      if (sector.sectorId == core.sectorId) continue;
      final x = centerX + sector.coordinates.x * scale;
      final y = centerY + sector.coordinates.y * scale;
      canvas.drawLine(Offset(coreX, coreY), Offset(x, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SectorConnectionPainter oldDelegate) =>
      oldDelegate.sectors != sectors;
}
