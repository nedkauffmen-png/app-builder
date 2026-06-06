import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/game_state_provider.dart';
import '../models/mission_model.dart';
import '../theme/app_theme.dart';
import '../widgets/countdown_timer_widget.dart';
import '../widgets/resource_chip_widget.dart';
import '../widgets/section_header_widget.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerAsync = ref.watch(playerProvider);
    final missionsAsync = ref.watch(activeMissionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('GALAXY FLEET'),
        actions: [
          playerAsync.whenData((p) => p).valueOrNull != null
              ? Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  child: _LevelBadge(
                      level: playerAsync.valueOrNull?.currentLevel ?? 1),
                )
              : const SizedBox.shrink(),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded,
                color: AppTheme.textSecondary),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.accentCyan,
        backgroundColor: AppTheme.bgCard,
        onRefresh: () async => ref.invalidate(playerProvider),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // ── Commander Banner ──────────────────────────────────────────
            SliverToBoxAdapter(
              child: playerAsync.when(
                loading: () =>
                    const ScifiLoader(message: 'Syncing fleet data...'),
                error: (e, _) => ScifiErrorCard(message: e.toString()),
                data: (player) {
                  if (player == null) return const _SignInPrompt();
                  return _CommanderBanner(player: player);
                },
              ),
            ),

            // ── Resource Overview ─────────────────────────────────────────
            SliverToBoxAdapter(
              child: playerAsync.whenData((p) => p).maybeWhen(
                    data: (player) {
                      if (player == null) return const SizedBox.shrink();
                      return _ResourceOverviewPanel(player: player);
                    },
                    orElse: () => const SizedBox.shrink(),
                  ),
            ),

            // ── Active Missions ───────────────────────────────────────────
            SliverPadding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: SectionHeader(
                  title: 'Active Missions',
                  subtitle: missionsAsync.valueOrNull?.length != null
                      ? '${missionsAsync.valueOrNull!.length} fleet(s) deployed'
                      : null,
                ),
              ),
            ),

            missionsAsync.when(
              loading: () => const SliverToBoxAdapter(
                child: ScifiLoader(message: 'Scanning missions...'),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: ScifiErrorCard(message: e.toString()),
              ),
              data: (missions) {
                if (missions.isEmpty) {
                  return const SliverToBoxAdapter(child: _EmptyMissions());
                }
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList.separated(
                    itemCount: missions.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 10),
                    itemBuilder: (_, i) => _ActiveMissionCard(
                      mission: missions[i],
                      ref: ref,
                    ),
                  ),
                );
              },
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }
}

// ─── Commander Banner ──────────────────────────────────────────────────────

class _CommanderBanner extends StatelessWidget {
  final dynamic player;
  const _CommanderBanner({required this.player});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.glowBorderDecoration(AppTheme.accentCyan),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppTheme.accentCyan.withValues(alpha: 0.3),
                  AppTheme.accentBlue.withValues(alpha: 0.3),
                ],
              ),
              border: Border.all(
                  color: AppTheme.accentCyan.withValues(alpha: 0.5),
                  width: 2),
            ),
            child: const Icon(Icons.person_rounded,
                color: AppTheme.accentCyan, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CMDR ${player.username}'.toUpperCase(),
                  style: GoogleFonts.orbitron(
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Level ${player.currentLevel} · Fleet Executive',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: AppTheme.textMuted),
        ],
      ),
    );
  }
}

// ─── Resource Overview Panel ───────────────────────────────────────────────

class _ResourceOverviewPanel extends StatelessWidget {
  final dynamic player;
  const _ResourceOverviewPanel({required this.player});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'FLEET RESOURCES',
            style: GoogleFonts.orbitron(
              color: AppTheme.textMuted,
              fontSize: 9,
              letterSpacing: 2.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _ResourceStatColumn(
                type: ResourceType.credits,
                amount: player.credits,
              ),
              _VerticalDivider(),
              _ResourceStatColumn(
                type: ResourceType.alloys,
                amount: player.alloys,
              ),
              _VerticalDivider(),
              _ResourceStatColumn(
                type: ResourceType.fuel,
                amount: player.fuel,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 40,
        color: AppTheme.bgCardBorder,
      );
}

class _ResourceStatColumn extends StatelessWidget {
  final ResourceType type;
  final int amount;
  const _ResourceStatColumn(
      {required this.type, required this.amount});

  @override
  Widget build(BuildContext context) {
    final config = type.config;
    return Column(
      children: [
        Icon(config.icon, color: config.color, size: 22),
        const SizedBox(height: 6),
        Text(
          _format(amount),
          style: TextStyle(
            color: config.color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          config.label,
          style: TextStyle(
            color: config.color.withValues(alpha: 0.6),
            fontSize: 10,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  static String _format(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// ─── Active Mission Card ───────────────────────────────────────────────────

class _ActiveMissionCard extends StatelessWidget {
  final MissionModel mission;
  final WidgetRef ref;

  const _ActiveMissionCard({required this.mission, required this.ref});

  @override
  Widget build(BuildContext context) {
    final isReady = mission.isTimerElapsed;
    final borderColor =
        isReady ? AppTheme.accentGreen : AppTheme.bgCardBorder;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: isReady
          ? AppTheme.glowBorderDecoration(AppTheme.accentGreen)
          : AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.accentCyan.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.rocket_launch_rounded,
                    color: AppTheme.accentCyan, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mission.title,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ID: ${mission.id.substring(0, 8).toUpperCase()}',
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 10,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusBadge(status: mission.status),
            ],
          ),

          const SizedBox(height: 14),

          // Countdown
          CountdownTimerWidget(
            mission: mission,
            onClaim: isReady ? () => _claimMission(context) : null,
          ),

          const SizedBox(height: 12),

          // Reward row
          ResourceRow(
            resources: mission.resourceReward,
            label: 'REWARD',
            compact: true,
          ),
        ],
      ),
    );
  }

  void _claimMission(BuildContext context) async {
    try {
      await ref
          .read(gameStateProvider.notifier)
          .claimMission(mission);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${mission.title} — rewards collected!',
              style: const TextStyle(color: AppTheme.accentGreen),
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString(),
                style: const TextStyle(color: AppTheme.accentRed)),
          ),
        );
      }
    }
  }
}

// ─── Status Badge ──────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final MissionStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      MissionStatus.active => ('ACTIVE', AppTheme.accentAmber),
      MissionStatus.completed => ('DONE', AppTheme.accentGreen),
      MissionStatus.pending => ('PENDING', AppTheme.textMuted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

// ─── Level Badge ───────────────────────────────────────────────────────────

class _LevelBadge extends StatelessWidget {
  final int level;
  const _LevelBadge({required this.level});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.accentCyan.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
            color: AppTheme.accentCyan.withValues(alpha: 0.4)),
      ),
      child: Text(
        'LVL $level',
        style: GoogleFonts.orbitron(
          color: AppTheme.accentCyan,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }
}

// ─── Empty State ───────────────────────────────────────────────────────────

class _EmptyMissions extends StatelessWidget {
  const _EmptyMissions();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(32),
      decoration: AppTheme.cardDecoration,
      child: Column(
        children: [
          Icon(
            Icons.radar_rounded,
            color: AppTheme.textMuted,
            size: 48,
          ),
          const SizedBox(height: 16),
          const Text(
            'No active deployments',
            style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          const Text(
            'Head to Logistics to dispatch your fleet.',
            style: TextStyle(
                color: AppTheme.textMuted, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─── Sign-In Prompt ────────────────────────────────────────────────────────

class _SignInPrompt extends ConsumerWidget {
  const _SignInPrompt();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.glowBorderDecoration(AppTheme.accentCyan),
      child: Column(
        children: [
          Text(
            'GALAXY FLEET EXECUTIVE',
            style: GoogleFonts.orbitron(
              color: AppTheme.accentCyan,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Co-Op Micro-Strategy Simulation',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.rocket_launch_rounded, size: 18),
            label: const Text('BEGIN COMMAND'),
            onPressed: () => ref
                .read(gameStateProvider.notifier)
                .signIn(username: 'Commander'),
          ),
        ],
      ),
    );
  }
}
