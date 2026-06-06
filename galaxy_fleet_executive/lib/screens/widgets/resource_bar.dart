import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/game_providers.dart';

/// Compact player resource display integrated across screens.
class ResourceBar extends ConsumerWidget {
  const ResourceBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resources = ref.watch(playerResourcesProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _ResourceChip(
            icon: Icons.monetization_on,
            label: '${resources.credits}',
            color: Colors.amber,
          ),
          _ResourceChip(
            icon: Icons.local_gas_station,
            label: '${resources.fuel}',
            color: Colors.orange,
          ),
          _ResourceChip(
            icon: Icons.construction,
            label: '${resources.alloy}',
            color: Colors.blueGrey,
          ),
          _ResourceChip(
            icon: Icons.bolt,
            label: '${resources.energy}',
            color: Colors.yellow,
          ),
          _ResourceChip(
            icon: Icons.flag,
            label: '${resources.influencePoints}',
            color: Colors.cyan,
          ),
        ],
      ),
    );
  }
}

class _ResourceChip extends StatelessWidget {
  const _ResourceChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
