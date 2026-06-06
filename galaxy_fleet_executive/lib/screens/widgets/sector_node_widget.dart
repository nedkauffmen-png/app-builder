import 'package:flutter/material.dart';

import '../../data/game_seed_data.dart';
import '../../models/sector_model.dart';

/// A single tactical node on the galaxy map.
class SectorNodeWidget extends StatelessWidget {
  const SectorNodeWidget({
    super.key,
    required this.sector,
    required this.isSelected,
    required this.onTap,
    this.scale = 1.0,
  });

  final SectorModel sector;
  final bool isSelected;
  final VoidCallback onTap;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final factionColor = Color(
      GameSeedData.factionColors[sector.controllingFaction] ?? 0xFF9E9E9E,
    );
    final factionLabel =
        GameSeedData.factionLabels[sector.controllingFaction] ?? 'Unknown';

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 48 * scale,
            height: 48 * scale,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: factionColor.withValues(alpha: 0.3),
              border: Border.all(
                color: isSelected ? Colors.white : factionColor,
                width: isSelected ? 3 : 2,
              ),
              boxShadow: [
                if (sector.isBattleActive)
                  BoxShadow(
                    color: Colors.red.withValues(alpha: 0.6),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                BoxShadow(
                  color: factionColor.withValues(alpha: 0.4),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Icon(
              sector.isBattleActive ? Icons.local_fire_department : Icons.hub,
              color: factionColor,
              size: 22 * scale,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sector.name ?? sector.sectorId,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey.shade300,
              fontSize: 10 * scale,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            factionLabel,
            style: TextStyle(
              color: factionColor,
              fontSize: 8 * scale,
            ),
          ),
          if (sector.resourceYieldMultiplier > 1)
            Text(
              '×${sector.resourceYieldMultiplier.toStringAsFixed(1)} yield',
              style: TextStyle(
                color: Colors.amber.shade300,
                fontSize: 7 * scale,
              ),
            ),
        ],
      ),
    );
  }
}
