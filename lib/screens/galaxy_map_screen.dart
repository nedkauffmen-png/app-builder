import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/blueprint_model.dart';
import '../models/sector_model.dart';
import '../providers/combat_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header_widget.dart';

class GalaxyMapScreen extends ConsumerWidget {
  const GalaxyMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sectors = ref.watch(allSectorsProvider);
    final blueprint = ref.watch(selectedBlueprintProvider);

    // Arrange sectors into a 3-column grid ordered by (row, col)
    final maxRow =
        sectors.fold(0, (prev, s) => s.gridRow > prev ? s.gridRow : prev);

    return Scaffold(
      appBar: AppBar(
        title: const Text('GALAXY MAP'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: _FleetReadout(blueprint: blueprint),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // ── Region header ───────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Contested Sectors',
                subtitle: '${sectors.length} sectors charted — deploy to conquer',
              ),
            ),
          ),

          // ── Sector Grid ─────────────────────────────────────────────────
          for (int row = 0; row <= maxRow; row++) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Container(
                      width: 3,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppTheme.textMuted,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'ROW ${row + 1}',
                      style: GoogleFonts.orbitron(
                        color: AppTheme.textMuted,
                        fontSize: 9,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverToBoxAdapter(
                child: _SectorRow(
                  sectors: sectors
                      .where((s) => s.gridRow == row)
                      .toList()
                    ..sort((a, b) => a.gridCol.compareTo(b.gridCol)),
                  blueprint: blueprint,
                ),
              ),
            ),
          ],

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

// ─── Sector Row ────────────────────────────────────────────────────────────

class _SectorRow extends StatelessWidget {
  final List<SectorModel> sectors;
  final BlueprintModel blueprint;

  const _SectorRow({required this.sectors, required this.blueprint});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: sectors
          .map(
            (s) => Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _SectorCard(sector: s, blueprint: blueprint),
              ),
            ),
          )
          .toList(),
    );
  }
}

// ─── Sector Card ───────────────────────────────────────────────────────────

class _SectorCard extends StatelessWidget {
  final SectorModel sector;
  final BlueprintModel blueprint;

  const _SectorCard({required this.sector, required this.blueprint});

  Color get _threatColor => switch (sector.threatLevel) {
        1 => AppTheme.accentGreen,
        2 => const Color(0xFF69F0AE),
        3 => AppTheme.accentAmber,
        4 => const Color(0xFFFF7043),
        _ => AppTheme.accentRed,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: AppTheme.glowBorderDecoration(_threatColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sector name
          Text(
            sector.name.toUpperCase(),
            style: GoogleFonts.orbitron(
              color: AppTheme.textPrimary,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 6),

          // Threat rating
          Row(
            children: List.generate(5, (i) {
              return Icon(
                i < sector.threatLevel
                    ? Icons.whatshot_rounded
                    : Icons.whatshot_outlined,
                color: i < sector.threatLevel
                    ? _threatColor
                    : AppTheme.textMuted,
                size: 12,
              );
            }),
          ),

          const SizedBox(height: 8),

          // Enemy faction
          Text(
            sector.enemyFleet.factionName,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 10,
              height: 1.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 8),

          // Loot preview
          _LootPreview(pool: sector.resourcePool),

          const SizedBox(height: 10),

          // Deploy button
          Consumer(
            builder: (context, ref, _) => SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ref.read(selectedSectorProvider.notifier).state = sector;
                  context.push('/combat', extra: {
                    'fleet': blueprint,
                    'sector': sector,
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _threatColor.withValues(alpha: 0.85),
                  foregroundColor: AppTheme.bgDeep,
                  padding:
                      const EdgeInsets.symmetric(vertical: 8),
                  textStyle: GoogleFonts.exo(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text('DEPLOY'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Loot Preview ──────────────────────────────────────────────────────────

class _LootPreview extends StatelessWidget {
  final Map<String, int> pool;
  const _LootPreview({required this.pool});

  @override
  Widget build(BuildContext context) {
    final entries = pool.entries.where((e) => e.value > 0).toList();
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: entries.map((e) {
        final color = switch (e.key) {
          'credits' => AppTheme.colorCredits,
          'alloys' => AppTheme.colorAlloys,
          _ => AppTheme.colorFuel,
        };
        final icon = switch (e.key) {
          'credits' => Icons.toll_rounded,
          'alloys' => Icons.hexagon_outlined,
          _ => Icons.local_fire_department_rounded,
        };
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 10),
            const SizedBox(width: 2),
            Text(
              _fmt(e.value),
              style: TextStyle(
                color: color,
                fontSize: 9,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  static String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// ─── Fleet Readout ─────────────────────────────────────────────────────────

class _FleetReadout extends StatelessWidget {
  final BlueprintModel blueprint;
  const _FleetReadout({required this.blueprint});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.accentBlue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
            color: AppTheme.accentBlue.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.flight_rounded,
              color: AppTheme.accentBlue, size: 13),
          const SizedBox(width: 5),
          Text(
            blueprint.name,
            style: const TextStyle(
              color: AppTheme.accentBlue,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
