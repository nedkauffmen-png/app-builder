import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/blueprint_model.dart';
import '../models/sector_model.dart';
import '../providers/game_state_provider.dart';
import '../services/combat_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header_widget.dart';

// ─── Combat Phase FSM ──────────────────────────────────────────────────────

enum _CombatPhase { preEngagement, battling, victory, defeat }

// ─── Screen ────────────────────────────────────────────────────────────────

class CombatTerminalScreen extends ConsumerStatefulWidget {
  final BlueprintModel playerFleet;
  final SectorModel sector;

  const CombatTerminalScreen({
    required this.playerFleet,
    required this.sector,
    super.key,
  });

  @override
  ConsumerState<CombatTerminalScreen> createState() =>
      _CombatTerminalScreenState();
}

class _CombatTerminalScreenState extends ConsumerState<CombatTerminalScreen>
    with TickerProviderStateMixin {
  // ── Combat result (computed synchronously on init) ─────────────────────
  late final CombatResult _result;

  // ── Animation state ────────────────────────────────────────────────────
  _CombatPhase _phase = _CombatPhase.preEngagement;
  int _revealedCount = 0;
  Timer? _logTimer;

  double _playerHpFraction = 1.0;
  double _enemyHpFraction = 1.0;
  bool _playerShieldAlert = false;
  bool _enemyShieldAlert = false;

  bool _lootClaimed = false;

  final ScrollController _scrollCtrl = ScrollController();

  // ── Animation controllers for the health bars ─────────────────────────
  late AnimationController _playerBarAnim;
  late AnimationController _enemyBarAnim;
  late Animation<double> _playerBarValue;
  late Animation<double> _enemyBarValue;

  @override
  void initState() {
    super.initState();

    _result = CombatSimulator().simulateBattle(
      widget.playerFleet,
      widget.sector,
    );

    _playerBarAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _enemyBarAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _playerBarValue =
        Tween<double>(begin: 1.0, end: 1.0).animate(_playerBarAnim);
    _enemyBarValue =
        Tween<double>(begin: 1.0, end: 1.0).animate(_enemyBarAnim);
  }

  @override
  void dispose() {
    _logTimer?.cancel();
    _scrollCtrl.dispose();
    _playerBarAnim.dispose();
    _enemyBarAnim.dispose();
    super.dispose();
  }

  // ── Battle Control ─────────────────────────────────────────────────────

  void _engage() {
    setState(() => _phase = _CombatPhase.battling);
    _logTimer = Timer.periodic(const Duration(milliseconds: 550), _tick);
  }

  void _tick(Timer timer) {
    if (_revealedCount >= _result.battleLog.length) {
      timer.cancel();
      setState(() {
        _phase = _result.isVictory
            ? _CombatPhase.victory
            : _CombatPhase.defeat;
      });
      return;
    }

    final entry = _result.battleLog[_revealedCount];

    // Update health bar targets
    _animateBar(
      _playerBarAnim,
      _playerHpFraction,
      entry.playerHealthFraction,
      (v) => _playerBarValue = v,
    );
    _animateBar(
      _enemyBarAnim,
      _enemyHpFraction,
      entry.enemyHealthFraction,
      (v) => _enemyBarValue = v,
    );

    setState(() {
      _revealedCount++;
      _playerHpFraction = entry.playerHealthFraction;
      _enemyHpFraction = entry.enemyHealthFraction;
      // Shield alert pulses for one tick when a pierce event hits
      _playerShieldAlert = !entry.isPlayerAttack && entry.shieldPierced;
      _enemyShieldAlert = entry.isPlayerAttack && entry.shieldPierced;
    });

    // Auto-scroll to newest entry
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _animateBar(
    AnimationController ctrl,
    double from,
    double to,
    void Function(Animation<double>) setter,
  ) {
    setter(Tween<double>(begin: from, end: to).animate(
      CurvedAnimation(parent: ctrl, curve: Curves.easeOut),
    ));
    ctrl.forward(from: 0);
  }

  // ── Claim Salvage ──────────────────────────────────────────────────────

  Future<void> _claimAndRetreat() async {
    if (_lootClaimed) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    try {
      await ref
          .read(gameStateProvider.notifier)
          .claimCombatLoot(_result.resourcesLooted);
      setState(() => _lootClaimed = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Salvage secured! Resources added to fleet depot.',
              style: TextStyle(color: AppTheme.accentGreen),
            ),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString(),
                style: const TextStyle(color: AppTheme.accentRed)),
          ),
        );
      }
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _phase != _CombatPhase.battling,
      child: Scaffold(
        backgroundColor: AppTheme.bgDeep,
        appBar: AppBar(
          title: Text(
            'COMBAT TERMINAL — ${widget.sector.name.toUpperCase()}',
            style: GoogleFonts.orbitron(
              color: AppTheme.accentCyan,
              fontSize: 12,
              letterSpacing: 1.5,
            ),
          ),
          leading: _phase != _CombatPhase.battling
              ? IconButton(
                  icon: const Icon(Icons.arrow_back_ios_rounded,
                      color: AppTheme.textSecondary),
                  onPressed: () => Navigator.of(context).pop(),
                )
              : const SizedBox.shrink(),
        ),
        body: Column(
          children: [
            // ── Fleet Status Panels ──────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: _FleetStatusPanel(
                      label: widget.playerFleet.name,
                      sublabel: 'YOUR FLEET',
                      hpFraction: _playerHpFraction,
                      barAnim: _playerBarValue,
                      barCtrl: _playerBarAnim,
                      shieldAlert: _playerShieldAlert,
                      isPlayer: true,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      children: [
                        Text(
                          'VS',
                          style: GoogleFonts.orbitron(
                            color: AppTheme.accentRed,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _FleetStatusPanel(
                      label: widget.sector.enemyFleet.factionName,
                      sublabel: 'ENEMY FLEET',
                      hpFraction: _enemyHpFraction,
                      barAnim: _enemyBarValue,
                      barCtrl: _enemyBarAnim,
                      shieldAlert: _enemyShieldAlert,
                      isPlayer: false,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ── Section header ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SectionHeader(
                title: 'Battle Log',
                subtitle: _phase == _CombatPhase.battling
                    ? 'Round ${_revealedCount > 0 ? _result.battleLog[_revealedCount - 1].round : 0} / ${_result.roundsElapsed}'
                    : _phase == _CombatPhase.preEngagement
                        ? 'Ready to engage — ${_result.battleLog.length} events projected'
                        : _result.isVictory
                            ? '★ VICTORY — ${_result.roundsElapsed} rounds'
                            : '✗ DEFEAT — ${_result.roundsElapsed} rounds',
              ),
            ),

            // ── Battle Log Viewer ─────────────────────────────────────────
            Expanded(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                decoration: AppTheme.cardDecoration,
                child: _phase == _CombatPhase.preEngagement
                    ? _PreEngagementView(
                        playerFleet: widget.playerFleet,
                        sector: widget.sector,
                        result: _result,
                      )
                    : _BattleLogList(
                        entries: _result.battleLog,
                        revealedCount: _revealedCount,
                        scrollController: _scrollCtrl,
                      ),
              ),
            ),

            // ── Action Button ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: _ActionButton(
                phase: _phase,
                result: _result,
                lootClaimed: _lootClaimed,
                onEngage: _engage,
                onClaim: _claimAndRetreat,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Fleet Status Panel ────────────────────────────────────────────────────

class _FleetStatusPanel extends StatelessWidget {
  final String label;
  final String sublabel;
  final double hpFraction;
  final Animation<double> barAnim;
  final AnimationController barCtrl;
  final bool shieldAlert;
  final bool isPlayer;

  const _FleetStatusPanel({
    required this.label,
    required this.sublabel,
    required this.hpFraction,
    required this.barAnim,
    required this.barCtrl,
    required this.shieldAlert,
    required this.isPlayer,
  });

  Color get _hpColor {
    if (hpFraction > 0.6) return AppTheme.accentGreen;
    if (hpFraction > 0.3) return AppTheme.accentAmber;
    return AppTheme.accentRed;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: AppTheme.glowBorderDecoration(
        isPlayer ? AppTheme.accentCyan : AppTheme.accentRed,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Labels
          Text(
            sublabel,
            style: TextStyle(
              color: isPlayer
                  ? AppTheme.accentCyan.withValues(alpha: 0.7)
                  : AppTheme.accentRed.withValues(alpha: 0.7),
              fontSize: 8,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 10),

          // HP bar
          _HullIntegrityBar(
            fraction: hpFraction,
            animation: barAnim,
            controller: barCtrl,
            color: _hpColor,
          ),

          const SizedBox(height: 6),

          // HP percentage
          Text(
            '${(hpFraction * 100).toStringAsFixed(0)}% HULL',
            style: TextStyle(
              color: _hpColor,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),

          const SizedBox(height: 8),

          // Shield status
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: shieldAlert
                  ? AppTheme.accentRed.withValues(alpha: 0.15)
                  : AppTheme.accentCyan.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: shieldAlert
                    ? AppTheme.accentRed.withValues(alpha: 0.6)
                    : AppTheme.accentCyan.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  shieldAlert
                      ? Icons.shield_outlined
                      : Icons.shield_rounded,
                  color: shieldAlert
                      ? AppTheme.accentRed
                      : AppTheme.accentCyan,
                  size: 10,
                ),
                const SizedBox(width: 4),
                Text(
                  shieldAlert ? 'BREACHED' : 'ACTIVE',
                  style: TextStyle(
                    color: shieldAlert
                        ? AppTheme.accentRed
                        : AppTheme.accentCyan,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Hull Integrity Bar ────────────────────────────────────────────────────

class _HullIntegrityBar extends AnimatedWidget {
  final double fraction;
  final Color color;
  final AnimationController controller;

  const _HullIntegrityBar({
    required this.fraction,
    required Animation<double> animation,
    required this.controller,
    required this.color,
  }) : super(listenable: animation);

  Animation<double> get _animation => listenable as Animation<double>;

  @override
  Widget build(BuildContext context) {
    final displayFraction = _animation.value;
    return LayoutBuilder(builder: (_, constraints) {
      return Stack(
        children: [
          Container(
            height: 10,
            width: constraints.maxWidth,
            decoration: BoxDecoration(
              color: AppTheme.bgCardBorder,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
            height: 10,
            width: constraints.maxWidth *
                displayFraction.clamp(0.0, 1.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.7),
                  color,
                ],
              ),
              borderRadius: BorderRadius.circular(5),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}

// ─── Pre-Engagement View ───────────────────────────────────────────────────

class _PreEngagementView extends StatelessWidget {
  final BlueprintModel playerFleet;
  final SectorModel sector;
  final CombatResult result;

  const _PreEngagementView({
    required this.playerFleet,
    required this.sector,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final enemy = sector.enemyFleet;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ENGAGEMENT BRIEF',
            style: GoogleFonts.orbitron(
              color: AppTheme.accentAmber,
              fontSize: 10,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 14),
          _MatchupRow(
            label: 'Your Laser',
            player: playerFleet.laserWeaponStat.toStringAsFixed(0),
            enemy: enemy.laserWeaponStat.toStringAsFixed(0),
          ),
          _MatchupRow(
            label: 'Speed',
            player: playerFleet.speedStat.toStringAsFixed(0),
            enemy: enemy.speedStat.toStringAsFixed(0),
          ),
          _MatchupRow(
            label: 'Weight',
            player: playerFleet.totalWeight.toStringAsFixed(0),
            enemy: enemy.totalWeight.toStringAsFixed(0),
          ),
          _MatchupRow(
            label: 'Shield',
            player: playerFleet.shieldCapacity.toStringAsFixed(0),
            enemy: enemy.shieldCapacity.toStringAsFixed(0),
          ),
          _MatchupRow(
            label: 'Hull HP',
            player: playerFleet.maxHealth.toStringAsFixed(0),
            enemy: enemy.maxHealth.toStringAsFixed(0),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.accentAmber.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                  color: AppTheme.accentAmber.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    color: AppTheme.accentAmber, size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Simulation ready — ${result.battleLog.length} events computed. '
                    'Press ENGAGE to begin playback.',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchupRow extends StatelessWidget {
  final String label;
  final String player;
  final String enemy;

  const _MatchupRow({
    required this.label,
    required this.player,
    required this.enemy,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              player,
              style: const TextStyle(
                color: AppTheme.accentCyan,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.left,
            ),
          ),
          Expanded(
            flex: 2,
            child: Center(
              child: Text(
                label.toUpperCase(),
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 9,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
          Expanded(
            child: Text(
              enemy,
              style: const TextStyle(
                color: AppTheme.accentRed,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Battle Log List ───────────────────────────────────────────────────────

class _BattleLogList extends StatelessWidget {
  final List<CombatLogEntry> entries;
  final int revealedCount;
  final ScrollController scrollController;

  const _BattleLogList({
    required this.entries,
    required this.revealedCount,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    if (revealedCount == 0) {
      return const ScifiLoader(message: 'Initiating combat sequence...');
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      itemCount: revealedCount,
      itemBuilder: (context, i) {
        final entry = entries[i];
        final isNew = i == revealedCount - 1;

        final textColor = entry.shieldPierced
            ? AppTheme.accentAmber
            : entry.isPlayerAttack
                ? AppTheme.accentCyan
                : AppTheme.accentRed;

        final bgColor = entry.shieldPierced
            ? AppTheme.accentAmber.withValues(alpha: 0.05)
            : entry.isPlayerAttack
                ? AppTheme.accentCyan.withValues(alpha: 0.04)
                : AppTheme.accentRed.withValues(alpha: 0.04);

        return AnimatedOpacity(
          duration: const Duration(milliseconds: 300),
          opacity: isNew ? 1.0 : 0.85,
          child: Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: isNew ? bgColor : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
              border: isNew
                  ? Border.all(
                      color: textColor.withValues(alpha: 0.2))
                  : null,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  entry.isPlayerAttack
                      ? Icons.chevron_right_rounded
                      : Icons.chevron_left_rounded,
                  color: textColor.withValues(alpha: 0.6),
                  size: 14,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    entry.message,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 11,
                      fontFamily: 'monospace',
                      height: 1.4,
                      fontWeight: entry.shieldPierced
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─── Action Button ─────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final _CombatPhase phase;
  final CombatResult result;
  final bool lootClaimed;
  final VoidCallback onEngage;
  final VoidCallback onClaim;

  const _ActionButton({
    required this.phase,
    required this.result,
    required this.lootClaimed,
    required this.onEngage,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    return switch (phase) {
      _CombatPhase.preEngagement => SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.play_arrow_rounded, size: 22),
            label: Text(
              'ENGAGE BATTLE',
              style: GoogleFonts.orbitron(
                  fontSize: 13, letterSpacing: 2, fontWeight: FontWeight.bold),
            ),
            onPressed: onEngage,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentAmber,
              foregroundColor: AppTheme.bgDeep,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
      _CombatPhase.battling => Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.bgCardBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor:
                      const AlwaysStoppedAnimation(AppTheme.accentCyan),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'BATTLE IN PROGRESS...',
                style: GoogleFonts.orbitron(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
      _CombatPhase.victory => SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.military_tech_rounded, size: 22),
            label: Text(
              lootClaimed
                  ? 'RETREATING...'
                  : 'CLAIM SALVAGE & RETREAT',
              style: GoogleFonts.orbitron(
                  fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.bold),
            ),
            onPressed: onClaim,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentGreen,
              foregroundColor: AppTheme.bgDeep,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
      _CombatPhase.defeat => SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.arrow_back_rounded, size: 18),
            label: Text(
              'RETREAT TO MAP',
              style: GoogleFonts.orbitron(
                  fontSize: 12, letterSpacing: 1.5),
            ),
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.accentRed,
              side: const BorderSide(color: AppTheme.accentRed, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
    };
  }
}
