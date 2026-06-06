import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/coop_project_provider.dart';
import '../providers/game_state_provider.dart';
import '../models/coop_project_model.dart';
import '../theme/app_theme.dart';
import '../widgets/resource_chip_widget.dart';
import '../widgets/section_header_widget.dart';

class HubScreen extends ConsumerWidget {
  const HubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectAsync = ref.watch(coopProjectProvider);
    final playerAsync = ref.watch(playerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ALLIANCE HUB'),
        actions: [
          projectAsync.whenData((p) => p).maybeWhen(
                data: (project) {
                  if (project == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: _ContributorBadge(
                        count: project.contributorCount),
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),
        ],
      ),
      body: projectAsync.when(
        loading: () => const ScifiLoader(message: 'Connecting to Alliance...'),
        error: (e, _) => ScifiErrorCard(message: e.toString()),
        data: (project) {
          if (project == null) {
            return const _NoProjectView();
          }
          return _HubBody(
            project: project,
            player: playerAsync.valueOrNull,
          );
        },
      ),
    );
  }
}

// ─── Hub Body ──────────────────────────────────────────────────────────────

class _HubBody extends ConsumerWidget {
  final CoopProjectModel project;
  final dynamic player;

  const _HubBody({required this.project, this.player});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomScrollView(
      slivers: [
        // ── Megastructure Hero ─────────────────────────────────────────
        SliverToBoxAdapter(
          child: _MegastructureHero(project: project),
        ),

        // ── Per-Resource Breakdown ─────────────────────────────────────
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Resource Breakdown',
              subtitle: '${project.contributorCount} allied commanders',
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          sliver: SliverToBoxAdapter(
            child: _ResourceBreakdownPanel(project: project),
          ),
        ),

        // ── Contribution Slider ────────────────────────────────────────
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Contribute Resources',
              subtitle: 'Donate from your fleet stockpile',
            ),
          ),
        ),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverToBoxAdapter(
            child: _ContributionPanel(
              project: project,
              player: player,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Megastructure Hero ────────────────────────────────────────────────────

class _MegastructureHero extends StatelessWidget {
  final CoopProjectModel project;
  const _MegastructureHero({required this.project});

  @override
  Widget build(BuildContext context) {
    final pct = project.overallProgress;
    final isComplete = project.isComplete;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.glowBorderDecoration(
        isComplete ? AppTheme.accentGreen : AppTheme.accentCyan,
      ),
      child: Column(
        children: [
          // Icon + title
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.accentCyan.withValues(alpha: 0.2),
                      AppTheme.accentBlue.withValues(alpha: 0.2),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.accentCyan.withValues(alpha: 0.4),
                  ),
                ),
                child: Icon(
                  isComplete
                      ? Icons.star_rounded
                      : Icons.account_balance_rounded,
                  color: isComplete
                      ? AppTheme.accentGreen
                      : AppTheme.accentCyan,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.title,
                      style: GoogleFonts.orbitron(
                        color: AppTheme.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isComplete
                          ? 'CONSTRUCTION COMPLETE'
                          : 'CONSTRUCTION IN PROGRESS',
                      style: TextStyle(
                        color: isComplete
                            ? AppTheme.accentGreen
                            : AppTheme.textSecondary,
                        fontSize: 10,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Large progress ring
          _CircularProgress(progress: pct),

          const SizedBox(height: 20),

          // Percentage + label
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${project.progressPercent.toStringAsFixed(1)}% COMPLETE',
                style: GoogleFonts.orbitron(
                  color: AppTheme.accentCyan,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                '${project.contributorCount} CONTRIBUTORS',
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 11,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Circular Progress Ring ────────────────────────────────────────────────

class _CircularProgress extends StatelessWidget {
  final double progress;
  const _CircularProgress({required this.progress});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      height: 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background circle
          CustomPaint(
            size: const Size(160, 160),
            painter: _RingPainter(progress: progress),
          ),
          // Center text
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.bolt_rounded,
                color: AppTheme.accentCyan,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: GoogleFonts.orbitron(
                  color: AppTheme.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  _RingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = (size.width / 2) - 12;
    const strokeWidth = 10.0;

    // Track
    final trackPaint = Paint()
      ..color = AppTheme.bgCardBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(Offset(cx, cy), radius, trackPaint);

    // Progress arc
    if (progress > 0) {
      final progressPaint = Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF00B8D4), AppTheme.accentCyan],
        ).createShader(Rect.fromCircle(
            center: Offset(cx, cy), radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: radius),
        -3.14159 / 2,
        2 * 3.14159 * progress,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

// ─── Resource Breakdown Panel ──────────────────────────────────────────────

class _ResourceBreakdownPanel extends StatelessWidget {
  final CoopProjectModel project;
  const _ResourceBreakdownPanel({required this.project});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        children: ResourceType.values
            .map((type) {
              final key = type.name;
              if (!(project.targetResources.containsKey(key))) {
                return const SizedBox.shrink();
              }
              return _ResourceProgressRow(
                type: type,
                current: project.currentResources[key] ?? 0,
                target: project.targetResources[key] ?? 1,
                progress: project.progressForResource(key),
              );
            })
            .toList(),
      ),
    );
  }
}

class _ResourceProgressRow extends StatelessWidget {
  final ResourceType type;
  final int current;
  final int target;
  final double progress;

  const _ResourceProgressRow({
    required this.type,
    required this.current,
    required this.target,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final config = type.config;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(config.icon, color: config.color, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    config.label,
                    style: TextStyle(
                      color: config.color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              Text(
                '${_fmt(current)} / ${_fmt(target)}',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: AppTheme.bgCardBorder,
            valueColor: AlwaysStoppedAnimation(config.color),
            minHeight: 5,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }

  static String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// ─── Contribution Panel ────────────────────────────────────────────────────

class _ContributionPanel extends ConsumerWidget {
  final CoopProjectModel project;
  final dynamic player;

  const _ContributionPanel({required this.project, this.player});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contribution = ref.watch(contributionProvider);
    final contributeState = ref.watch(coopContributeProvider);
    final isLoading = contributeState.isLoading;

    final maxCredits = player?.credits ?? 0;
    final maxAlloys = player?.alloys ?? 0;
    final maxFuel = player?.fuel ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Player resource context
          if (player != null) ...[
            Row(
              children: [
                const Text(
                  'YOUR STOCKPILE',
                  style: TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 9,
                    letterSpacing: 2,
                  ),
                ),
                const Spacer(),
                ResourceChip(
                    type: ResourceType.credits,
                    amount: player.credits,
                    compact: true),
                const SizedBox(width: 6),
                ResourceChip(
                    type: ResourceType.alloys,
                    amount: player.alloys,
                    compact: true),
                const SizedBox(width: 6),
                ResourceChip(
                    type: ResourceType.fuel,
                    amount: player.fuel,
                    compact: true),
              ],
            ),
            const SizedBox(height: 16),
            const ScifiDivider(),
            const SizedBox(height: 16),
          ],

          // Sliders
          _ContributionSlider(
            type: ResourceType.credits,
            value: contribution.credits.toDouble(),
            max: maxCredits.toDouble(),
            onChanged: (v) => ref
                .read(contributionProvider.notifier)
                .setCredits(v.round()),
          ),
          const SizedBox(height: 12),
          _ContributionSlider(
            type: ResourceType.alloys,
            value: contribution.alloys.toDouble(),
            max: maxAlloys.toDouble(),
            onChanged: (v) => ref
                .read(contributionProvider.notifier)
                .setAlloys(v.round()),
          ),
          const SizedBox(height: 12),
          _ContributionSlider(
            type: ResourceType.fuel,
            value: contribution.fuel.toDouble(),
            max: maxFuel.toDouble(),
            onChanged: (v) => ref
                .read(contributionProvider.notifier)
                .setFuel(v.round()),
          ),

          const SizedBox(height: 20),

          // Confirm button
          SizedBox(
            width: double.infinity,
            child: isLoading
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
                    onPressed: contribution.isEmpty
                        ? null
                        : () => _contribute(context, ref, contribution),
                    icon: const Icon(Icons.volunteer_activism_rounded,
                        size: 18),
                    label: Text(
                      contribution.isEmpty
                          ? 'SELECT RESOURCES TO DONATE'
                          : 'CONTRIBUTE  ${contribution.total} UNITS',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: contribution.isEmpty
                          ? AppTheme.bgCardBorder
                          : AppTheme.accentCyan,
                      foregroundColor: contribution.isEmpty
                          ? AppTheme.textMuted
                          : AppTheme.bgDeep,
                    ),
                  ),
          ),

          if (contributeState.hasError) ...[
            const SizedBox(height: 8),
            Text(
              contributeState.error.toString(),
              style: const TextStyle(
                  color: AppTheme.accentRed, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _contribute(
    BuildContext context,
    WidgetRef ref,
    ContributionState contribution,
  ) async {
    try {
      await ref.read(coopContributeProvider.notifier).contribute(
            projectId: project.projectId,
            contribution: contribution.toMap(),
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Resources contributed to the Alliance!',
              style: TextStyle(color: AppTheme.accentGreen),
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString(),
                style:
                    const TextStyle(color: AppTheme.accentRed)),
          ),
        );
      }
    }
  }
}

// ─── Contribution Slider ───────────────────────────────────────────────────

class _ContributionSlider extends StatelessWidget {
  final ResourceType type;
  final double value;
  final double max;
  final ValueChanged<double> onChanged;

  const _ContributionSlider({
    required this.type,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final config = type.config;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(config.icon, color: config.color, size: 14),
                const SizedBox(width: 6),
                Text(
                  config.label,
                  style: TextStyle(
                    color: config.color,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Text(
              '${value.round()} / ${max.round()}',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: config.color,
            thumbColor: config.color,
            overlayColor: config.color.withValues(alpha: 0.15),
            inactiveTrackColor: AppTheme.bgCardBorder,
          ),
          child: Slider(
            value: max == 0 ? 0 : value.clamp(0, max),
            min: 0,
            max: max == 0 ? 1 : max,
            divisions: max == 0 ? 1 : max.round().clamp(1, 100),
            label: value.round().toString(),
            onChanged: max == 0 ? null : onChanged,
          ),
        ),
      ],
    );
  }
}

// ─── Contributor Badge ─────────────────────────────────────────────────────

class _ContributorBadge extends StatelessWidget {
  final int count;
  const _ContributorBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.accentPurple.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
            color: AppTheme.accentPurple.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.groups_rounded,
              color: AppTheme.accentPurple, size: 14),
          const SizedBox(width: 5),
          Text(
            '$count',
            style: GoogleFonts.orbitron(
              color: AppTheme.accentPurple,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── No Project View ───────────────────────────────────────────────────────

class _NoProjectView extends StatelessWidget {
  const _NoProjectView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.public_off_rounded,
              color: AppTheme.textMuted, size: 56),
          const SizedBox(height: 16),
          const Text(
            'No active alliance project',
            style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          const Text(
            'Check back later or seed sample data.',
            style:
                TextStyle(color: AppTheme.textMuted, fontSize: 12),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Consumer(
            builder: (ctx, ref, _) => OutlinedButton.icon(
              icon: const Icon(Icons.science_rounded, size: 16),
              label: const Text('SEED SAMPLE DATA'),
              onPressed: () =>
                  ref.read(gameStateProvider.notifier).seedSampleData(),
            ),
          ),
        ],
      ),
    );
  }
}
