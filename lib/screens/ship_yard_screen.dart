import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/blueprint_model.dart';
import '../providers/combat_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header_widget.dart';

class ShipYardScreen extends ConsumerWidget {
  const ShipYardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blueprints = ref.watch(allBlueprintsProvider);
    final selected = ref.watch(selectedBlueprintProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SHIP YARD'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: _ActiveFleetChip(fleet: selected),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Blueprint Registry',
                subtitle: '${blueprints.length} hull designs on file',
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            sliver: SliverList.separated(
              itemCount: blueprints.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) => _BlueprintCard(
                blueprint: blueprints[i],
                isActive: blueprints[i] == selected,
                onSelect: () => ref
                    .read(selectedBlueprintProvider.notifier)
                    .state = blueprints[i],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Blueprint Card ────────────────────────────────────────────────────────

class _BlueprintCard extends StatelessWidget {
  final BlueprintModel blueprint;
  final bool isActive;
  final VoidCallback onSelect;

  const _BlueprintCard({
    required this.blueprint,
    required this.isActive,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(16),
      decoration: isActive
          ? AppTheme.glowBorderDecoration(AppTheme.accentCyan)
          : AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Row(
            children: [
              _ShipClassIcon(cls: blueprint.shipClass),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      blueprint.name,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      blueprint.shipClass.label,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
              if (isActive)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.accentCyan.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                        color: AppTheme.accentCyan.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    'ACTIVE FLEET',
                    style: GoogleFonts.orbitron(
                      color: AppTheme.accentCyan,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // ── Stat Grid ───────────────────────────────────────────────────
          _StatGrid(blueprint: blueprint),

          const SizedBox(height: 14),

          // ── Description ─────────────────────────────────────────────────
          Text(
            blueprint.shipClass.description,
            style: const TextStyle(
              color: AppTheme.textMuted,
              fontSize: 12,
              height: 1.4,
            ),
          ),

          const SizedBox(height: 14),

          // ── Deploy Button ────────────────────────────────────────────────
          if (!isActive)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.rocket_launch_rounded, size: 16),
                label: const Text('DEPLOY AS ACTIVE FLEET'),
                onPressed: onSelect,
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Ship Class Icon ───────────────────────────────────────────────────────

class _ShipClassIcon extends StatelessWidget {
  final ShipClass cls;
  const _ShipClassIcon({required this.cls});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (cls) {
      ShipClass.fighter => (Icons.flight_rounded, AppTheme.accentCyan),
      ShipClass.destroyer => (Icons.shield_rounded, AppTheme.accentBlue),
      ShipClass.battlecruiser => (Icons.local_fire_department_rounded, AppTheme.accentAmber),
      ShipClass.dreadnought => (Icons.warning_amber_rounded, AppTheme.accentRed),
    };

    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Icon(icon, color: color, size: 26),
    );
  }
}

// ─── Stat Grid ─────────────────────────────────────────────────────────────

class _StatGrid extends StatelessWidget {
  final BlueprintModel blueprint;
  const _StatGrid({required this.blueprint});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            _StatBar(
              label: 'LASER',
              icon: Icons.bolt_rounded,
              value: blueprint.laserWeaponStat,
              maxValue: 200,
              color: AppTheme.accentRed,
            ),
            const SizedBox(width: 12),
            _StatBar(
              label: 'SHIELD',
              icon: Icons.shield_rounded,
              value: blueprint.shieldCapacity,
              maxValue: 200,
              color: AppTheme.accentCyan,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _StatBar(
              label: 'SPEED',
              icon: Icons.speed_rounded,
              value: blueprint.speedStat,
              maxValue: 100,
              color: AppTheme.accentGreen,
            ),
            const SizedBox(width: 12),
            _StatBar(
              label: 'HP',
              icon: Icons.favorite_rounded,
              value: blueprint.maxHealth,
              maxValue: 1200,
              color: AppTheme.accentAmber,
            ),
          ],
        ),
      ],
    );
  }
}

class _StatBar extends StatelessWidget {
  final String label;
  final IconData icon;
  final double value;
  final double maxValue;
  final Color color;

  const _StatBar({
    required this.label,
    required this.icon,
    required this.value,
    required this.maxValue,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final fraction = (value / maxValue).clamp(0.0, 1.0);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 12),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: color.withValues(alpha: 0.8),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              const Spacer(),
              Text(
                value.toStringAsFixed(0),
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LayoutBuilder(builder: (context, constraints) {
            return Stack(
              children: [
                Container(
                  height: 5,
                  width: constraints.maxWidth,
                  decoration: BoxDecoration(
                    color: AppTheme.bgCardBorder,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                Container(
                  height: 5,
                  width: constraints.maxWidth * fraction,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.4),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

// ─── Active Fleet Chip ─────────────────────────────────────────────────────

class _ActiveFleetChip extends StatelessWidget {
  final BlueprintModel fleet;
  const _ActiveFleetChip({required this.fleet});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.accentGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
            color: AppTheme.accentGreen.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_rounded,
              color: AppTheme.accentGreen, size: 13),
          const SizedBox(width: 5),
          Text(
            fleet.name,
            style: const TextStyle(
              color: AppTheme.accentGreen,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
