import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A compact chip that displays a resource icon, label, and amount.
class ResourceChip extends StatelessWidget {
  final ResourceType type;
  final int amount;
  final bool compact;

  const ResourceChip({
    required this.type,
    required this.amount,
    this.compact = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final config = type.config;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 7,
      ),
      decoration: BoxDecoration(
        color: config.color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: config.color.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(config.icon, color: config.color, size: compact ? 13 : 16),
          SizedBox(width: compact ? 4 : 6),
          Text(
            _format(amount),
            style: TextStyle(
              color: config.color,
              fontSize: compact ? 11 : 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          if (!compact) ...[
            const SizedBox(width: 4),
            Text(
              config.label,
              style: TextStyle(
                color: config.color.withValues(alpha: 0.7),
                fontSize: 10,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _format(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// ─── Resource Row (cost or reward) ────────────────────────────────────────

class ResourceRow extends StatelessWidget {
  final Map<String, int> resources;
  final String? label;
  final bool compact;

  const ResourceRow({
    required this.resources,
    this.label,
    this.compact = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final entries = resources.entries.where((e) => e.value > 0).toList();
    if (entries.isEmpty) return const SizedBox.shrink();

    return Row(
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: const TextStyle(
              color: AppTheme.textMuted,
              fontSize: 10,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(width: 8),
        ],
        Wrap(
          spacing: 6,
          children: entries
              .map(
                (e) => ResourceChip(
                  type: ResourceType.fromKey(e.key),
                  amount: e.value,
                  compact: compact,
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

// ─── Resource Type Enum ────────────────────────────────────────────────────

enum ResourceType { credits, alloys, fuel }

extension ResourceTypeX on ResourceType {
  _ResourceConfig get config => switch (this) {
        ResourceType.credits => const _ResourceConfig(
            label: 'CR',
            icon: Icons.toll_rounded,
            color: AppTheme.colorCredits,
          ),
        ResourceType.alloys => const _ResourceConfig(
            label: 'AL',
            icon: Icons.hexagon_outlined,
            color: AppTheme.colorAlloys,
          ),
        ResourceType.fuel => const _ResourceConfig(
            label: 'FU',
            icon: Icons.local_fire_department_rounded,
            color: AppTheme.colorFuel,
          ),
      };

  static ResourceType fromKey(String key) => switch (key) {
        'credits' => ResourceType.credits,
        'alloys' => ResourceType.alloys,
        'fuel' => ResourceType.fuel,
        _ => ResourceType.credits,
      };
}

class _ResourceConfig {
  final String label;
  final IconData icon;
  final Color color;

  const _ResourceConfig(
      {required this.label, required this.icon, required this.color});
}
