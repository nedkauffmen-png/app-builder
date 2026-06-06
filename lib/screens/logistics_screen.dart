import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/game_state_provider.dart';
import '../models/mission_model.dart';
import '../theme/app_theme.dart';
import '../widgets/resource_chip_widget.dart';
import '../widgets/section_header_widget.dart';

// ─── Filter State ──────────────────────────────────────────────────────────

enum LogisticsFilter { available, active, completed }

final _filterProvider =
    StateProvider<LogisticsFilter>((ref) => LogisticsFilter.available);

// ─── Screen ────────────────────────────────────────────────────────────────

class LogisticsScreen extends ConsumerWidget {
  const LogisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(_filterProvider);
    final catalogAsync = ref.watch(missionCatalogProvider);
    final activeAsync = ref.watch(activeMissionsProvider);
    final playerAsync = ref.watch(playerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('LOGISTICS'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: _FilterTabBar(current: filter),
        ),
      ),
      body: switch (filter) {
        LogisticsFilter.available => _AvailableTab(
            catalogAsync: catalogAsync,
            playerAsync: playerAsync,
            ref: ref,
          ),
        LogisticsFilter.active => _ActiveTab(
            missionsAsync: activeAsync,
          ),
        LogisticsFilter.completed => _CompletedTab(ref: ref),
      },
    );
  }
}

// ─── Filter Tab Bar ────────────────────────────────────────────────────────

class _FilterTabBar extends ConsumerWidget {
  final LogisticsFilter current;
  const _FilterTabBar({required this.current});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      color: AppTheme.bgCard,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: LogisticsFilter.values
            .map(
              (f) => Expanded(
                child: GestureDetector(
                  onTap: () =>
                      ref.read(_filterProvider.notifier).state = f,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: current == f
                          ? AppTheme.accentCyan.withValues(alpha: 0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: current == f
                            ? AppTheme.accentCyan.withValues(alpha: 0.5)
                            : Colors.transparent,
                      ),
                    ),
                    child: Text(
                      f.name.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.exo(
                        color: current == f
                            ? AppTheme.accentCyan
                            : AppTheme.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

// ─── Available Missions Tab ────────────────────────────────────────────────

class _AvailableTab extends StatelessWidget {
  final AsyncValue<List<MissionModel>> catalogAsync;
  final AsyncValue<dynamic> playerAsync;
  final WidgetRef ref;

  const _AvailableTab({
    required this.catalogAsync,
    required this.playerAsync,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    return catalogAsync.when(
      loading: () =>
          const ScifiLoader(message: 'Scanning mission catalog...'),
      error: (e, _) => ScifiErrorCard(message: e.toString()),
      data: (missions) {
        if (missions.isEmpty) {
          return const _EmptyCatalog();
        }
        final player = playerAsync.valueOrNull;
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: missions.length + 1,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            if (i == 0) {
              return SectionHeader(
                title: 'Mission Catalog',
                subtitle: '${missions.length} contract(s) available',
              );
            }
            return _MissionCatalogCard(
              mission: missions[i - 1],
              player: player,
              ref: ref,
            );
          },
        );
      },
    );
  }
}

// ─── Mission Catalog Card ──────────────────────────────────────────────────

class _MissionCatalogCard extends StatefulWidget {
  final MissionModel mission;
  final dynamic player;
  final WidgetRef ref;

  const _MissionCatalogCard({
    required this.mission,
    required this.player,
    required this.ref,
  });

  @override
  State<_MissionCatalogCard> createState() => _MissionCatalogCardState();
}

class _MissionCatalogCardState extends State<_MissionCatalogCard> {
  bool _loading = false;

  bool get _canAfford =>
      widget.player?.canAfford(widget.mission.resourceCost) ?? false;

  @override
  Widget build(BuildContext context) {
    final mission = widget.mission;
    final durationLabel = _formatDuration(mission.durationSeconds);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + duration
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.bgSurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.bgCardBorder),
                ),
                child: const Icon(Icons.route_rounded,
                    color: AppTheme.accentBlue, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mission.title,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.access_time_rounded,
                            color: AppTheme.textMuted, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          durationLabel,
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 11,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Cost / Reward rows
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ResourceLabel('COST', AppTheme.accentRed),
                    const SizedBox(height: 6),
                    ResourceRow(
                        resources: mission.resourceCost, compact: true),
                  ],
                ),
              ),
              Container(
                  width: 1,
                  height: 40,
                  color: AppTheme.bgCardBorder,
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ResourceLabel('REWARD', AppTheme.accentGreen),
                    const SizedBox(height: 6),
                    ResourceRow(
                        resources: mission.resourceReward,
                        compact: true),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Dispatch button
          SizedBox(
            width: double.infinity,
            child: _loading
                ? const Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(
                            AppTheme.accentCyan),
                      ),
                    ),
                  )
                : ElevatedButton.icon(
                    onPressed: _canAfford ? _dispatch : null,
                    icon: const Icon(Icons.send_rounded, size: 16),
                    label: Text(
                      _canAfford ? 'DISPATCH FLEET' : 'INSUFFICIENT RESOURCES',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _canAfford
                          ? AppTheme.accentCyan
                          : AppTheme.bgCardBorder,
                      foregroundColor: _canAfford
                          ? AppTheme.bgDeep
                          : AppTheme.textMuted,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _dispatch() async {
    setState(() => _loading = true);
    try {
      await widget.ref
          .read(gameStateProvider.notifier)
          .dispatchMission(widget.mission);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Fleet dispatched: ${widget.mission.title}',
              style:
                  const TextStyle(color: AppTheme.accentGreen),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString(),
                style:
                    const TextStyle(color: AppTheme.accentRed)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  static String _formatDuration(int seconds) {
    if (seconds < 60) return '$seconds seconds';
    if (seconds < 3600) return '${seconds ~/ 60} minutes';
    return '${seconds ~/ 3600}h ${(seconds % 3600) ~/ 60}m';
  }
}

class _ResourceLabel extends StatelessWidget {
  final String text;
  final Color color;
  const _ResourceLabel(this.text, this.color);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(
          color: color.withValues(alpha: 0.7),
          fontSize: 9,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      );
}

// ─── Active / In-Progress Tab ──────────────────────────────────────────────

class _ActiveTab extends StatelessWidget {
  final AsyncValue<List<MissionModel>> missionsAsync;
  const _ActiveTab({required this.missionsAsync});

  @override
  Widget build(BuildContext context) {
    return missionsAsync.when(
      loading: () => const ScifiLoader(),
      error: (e, _) => ScifiErrorCard(message: e.toString()),
      data: (missions) {
        if (missions.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.hourglass_empty_rounded,
                    color: AppTheme.textMuted, size: 48),
                const SizedBox(height: 12),
                Text(
                  'No fleets underway',
                  style: GoogleFonts.exo(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Dispatch a mission from the Available tab.',
                  style:
                      TextStyle(color: AppTheme.textMuted, fontSize: 12),
                ),
              ],
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: missions.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) => _ActiveMissionRow(mission: missions[i]),
        );
      },
    );
  }
}

class _ActiveMissionRow extends StatelessWidget {
  final MissionModel mission;
  const _ActiveMissionRow({required this.mission});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(mission.title,
              style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: mission.progress,
            backgroundColor: AppTheme.bgCardBorder,
            valueColor: AlwaysStoppedAnimation(
              mission.isTimerElapsed
                  ? AppTheme.accentGreen
                  : AppTheme.accentCyan,
            ),
            minHeight: 5,
            borderRadius: BorderRadius.circular(3),
          ),
          const SizedBox(height: 6),
          Text(
            mission.remainingTimeLabel,
            style: TextStyle(
              color: mission.isTimerElapsed
                  ? AppTheme.accentGreen
                  : AppTheme.textSecondary,
              fontSize: 11,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Completed Tab ─────────────────────────────────────────────────────────

class _CompletedTab extends ConsumerWidget {
  final WidgetRef ref;
  const _CompletedTab({required this.ref});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(authStateProvider).valueOrNull;
    if (uid == null) {
      return const Center(
        child: Text('Sign in to view history.',
            style: TextStyle(color: AppTheme.textSecondary)),
      );
    }
    final completedAsync = ref.watch(_completedMissionsProvider(uid));
    return completedAsync.when(
      loading: () => const ScifiLoader(),
      error: (e, _) => ScifiErrorCard(message: e.toString()),
      data: (missions) {
        if (missions.isEmpty) {
          return const Center(
            child: Text('No completed missions yet.',
                style: TextStyle(color: AppTheme.textSecondary)),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: missions.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, i) {
            final m = missions[i];
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: AppTheme.cardDecoration,
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded,
                      color: AppTheme.accentGreen, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(m.title,
                        style: const TextStyle(
                            color: AppTheme.textPrimary, fontSize: 13)),
                  ),
                  ResourceRow(
                      resources: m.resourceReward, compact: true),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// Inline provider for completed missions
final _completedMissionsProvider =
    StreamProvider.family<List<MissionModel>, String>((ref, uid) {
  final svc = ref.watch(firebaseServiceProvider);
  return svc.completedMissionsStream(uid);
});

// ─── Empty Catalog ─────────────────────────────────────────────────────────

class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off_rounded,
              color: AppTheme.textMuted, size: 48),
          const SizedBox(height: 12),
          const Text('No missions available',
              style: TextStyle(
                  color: AppTheme.textSecondary, fontSize: 14)),
          const SizedBox(height: 16),
          Consumer(
            builder: (context, ref, _) => OutlinedButton.icon(
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text('SEED SAMPLE DATA'),
              onPressed: () => ref
                  .read(gameStateProvider.notifier)
                  .seedSampleData(),
            ),
          ),
        ],
      ),
    );
  }
}
