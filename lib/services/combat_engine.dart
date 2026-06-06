import 'dart:math';
import '../models/blueprint_model.dart';
import '../models/sector_model.dart';

// ─── Data Transfer Objects ─────────────────────────────────────────────────

/// A single combat event (one attack from either side) within a battle round.
class CombatLogEntry {
  /// 1-based round counter.
  final int round;

  /// True when the player fleet attacked; false when the enemy attacked.
  final bool isPlayerAttack;

  /// Pre-formatted display string shown in the Battle Log Viewer.
  final String message;

  /// Player hull-integrity fraction [0.0 – 1.0] after this event.
  final double playerHealthFraction;

  /// Enemy hull-integrity fraction [0.0 – 1.0] after this event.
  final double enemyHealthFraction;

  final double damageDealt;
  final bool shieldPierced;

  const CombatLogEntry({
    required this.round,
    required this.isPlayerAttack,
    required this.message,
    required this.playerHealthFraction,
    required this.enemyHealthFraction,
    required this.damageDealt,
    required this.shieldPierced,
  });
}

/// Structured summary returned by [CombatSimulator.simulateBattle].
class CombatResult {
  /// `'player'` or `'enemy'`.
  final String winnerId;
  final int roundsElapsed;

  /// Non-empty only on player victory; mirrors [SectorModel.resourcePool].
  final Map<String, int> resourcesLooted;

  /// Raw HP remaining on the player's hull after battle (0 on defeat).
  final double remainingShipHealth;

  /// Fraction [0.0 – 1.0] of max health still intact.
  final double remainingShipHealthFraction;

  /// Full chronological event log used to animate the Battle Log Viewer.
  final List<CombatLogEntry> battleLog;

  final bool isVictory;

  const CombatResult({
    required this.winnerId,
    required this.roundsElapsed,
    required this.resourcesLooted,
    required this.remainingShipHealth,
    required this.remainingShipHealthFraction,
    required this.battleLog,
    required this.isVictory,
  });
}

// ─── Internal ──────────────────────────────────────────────────────────────

class _AttackResult {
  final double rawDamage;
  final double actualDamage;
  final bool shieldPierced;

  const _AttackResult({
    required this.rawDamage,
    required this.actualDamage,
    required this.shieldPierced,
  });
}

// ─── Combat Simulator ──────────────────────────────────────────────────────

/// Pure-Dart automated turn-based combat resolver.
///
/// All methods are synchronous — call [simulateBattle] and receive the
/// complete [CombatResult] instantly. The UI layer animates through
/// [CombatResult.battleLog] at its own pace.
///
/// ## Formulas
///
/// ```
/// Damage Dealt   = (AttackerLaserWeaponStat × FactionDamageModifier)
///                  − (DefenderShieldCapacity × 0.15)
///
/// Shield Pierce  = AttackerSpeedStat / DefenderTotalWeightStat  → probability
///
/// Shield Pierced → bypass mitigation:
///   actualDamage = AttackerLaserWeaponStat × FactionDamageModifier
///
/// Shield Held    → apply mitigation:
///   actualDamage = (AttackerLaserWeaponStat × FactionDamageModifier)
///                  − (DefenderShieldCapacity × 0.15)
/// ```
///
/// Minimum damage per hit is clamped to [_kMinDamage].
/// Maximum rounds is clamped to [_kMaxRounds] to prevent infinite loops.
class CombatSimulator {
  static const int _kMaxRounds = 120;
  static const double _kMinDamage = 1.0;

  /// Maximum shield-pierce probability cap (95 %) — prevents instakill loops.
  static const double _kMaxPierceChance = 0.95;

  final Random _rng;

  /// Optionally pass a [seed] for deterministic/testable battles.
  CombatSimulator({int? seed}) : _rng = seed != null ? Random(seed) : Random();

  // ─── Public API ───────────────────────────────────────────────────────────

  /// Runs a full automated battle between [playerFleet] and the enemy defined
  /// inside [enemyNode.enemyFleet].
  ///
  /// Returns a [CombatResult] containing the full event log and structured
  /// outcome data.
  CombatResult simulateBattle(
    BlueprintModel playerFleet,
    SectorModel enemyNode,
  ) {
    final enemy = enemyNode.enemyFleet;

    double playerHP = playerFleet.maxHealth;
    double enemyHP = enemy.maxHealth;

    final log = <CombatLogEntry>[];
    int round = 0;

    while (playerHP > 0 && enemyHP > 0 && round < _kMaxRounds) {
      round++;

      // ── Player attacks enemy ────────────────────────────────────────────
      final pAtk = _resolveAttack(
        attackerLaser: playerFleet.laserWeaponStat,
        factionMod: playerFleet.factionDamageMod,
        defenderShield: enemy.shieldCapacity,
        attackerSpeed: playerFleet.speedStat,
        defenderWeight: enemy.totalWeight,
      );

      enemyHP = max(0.0, enemyHP - pAtk.actualDamage);

      final pPierce = pAtk.shieldPierced ? '  ⚡ SHIELD PIERCED!' : '';
      log.add(CombatLogEntry(
        round: round,
        isPlayerAttack: true,
        message:
            '[Round $round] ${playerFleet.name} Laser Array dealing '
            '${pAtk.actualDamage.toStringAsFixed(0)} DMG '
            'to ${enemy.factionName} Shields!$pPierce',
        playerHealthFraction:
            (playerHP / playerFleet.maxHealth).clamp(0.0, 1.0),
        enemyHealthFraction: (enemyHP / enemy.maxHealth).clamp(0.0, 1.0),
        damageDealt: pAtk.actualDamage,
        shieldPierced: pAtk.shieldPierced,
      ));

      if (enemyHP <= 0) break;

      // ── Enemy attacks player ────────────────────────────────────────────
      final eAtk = _resolveAttack(
        attackerLaser: enemy.laserWeaponStat,
        factionMod: enemy.factionDamageMod,
        defenderShield: playerFleet.shieldCapacity,
        attackerSpeed: enemy.speedStat,
        defenderWeight: playerFleet.totalWeight,
      );

      playerHP = max(0.0, playerHP - eAtk.actualDamage);

      final ePierce = eAtk.shieldPierced ? '  ⚡ SHIELD PIERCED!' : '';
      log.add(CombatLogEntry(
        round: round,
        isPlayerAttack: false,
        message:
            '[Round $round] ${enemy.factionName} returning fire — '
            '${eAtk.actualDamage.toStringAsFixed(0)} DMG '
            'to your hull!$ePierce',
        playerHealthFraction:
            (playerHP / playerFleet.maxHealth).clamp(0.0, 1.0),
        enemyHealthFraction: (enemyHP / enemy.maxHealth).clamp(0.0, 1.0),
        damageDealt: eAtk.actualDamage,
        shieldPierced: eAtk.shieldPierced,
      ));
    }

    final isVictory = enemyHP <= 0;
    final hpFraction =
        playerFleet.maxHealth > 0
            ? (max(0.0, playerHP) / playerFleet.maxHealth).clamp(0.0, 1.0)
            : 0.0;

    return CombatResult(
      winnerId: isVictory ? 'player' : 'enemy',
      roundsElapsed: round,
      resourcesLooted:
          isVictory ? Map<String, int>.from(enemyNode.resourcePool) : {},
      remainingShipHealth: max(0.0, playerHP),
      remainingShipHealthFraction: hpFraction,
      battleLog: log,
      isVictory: isVictory,
    );
  }

  // ─── Private Helpers ─────────────────────────────────────────────────────

  _AttackResult _resolveAttack({
    required double attackerLaser,
    required double factionMod,
    required double defenderShield,
    required double attackerSpeed,
    required double defenderWeight,
  }) {
    final rawDamage = attackerLaser * factionMod;

    // Shield pierce probability: AttackerSpeed / DefenderWeight
    final pierceProbability = defenderWeight > 0
        ? (attackerSpeed / defenderWeight).clamp(0.0, _kMaxPierceChance)
        : 0.0;

    final shieldPierced = _rng.nextDouble() < pierceProbability;

    // Apply formula:
    //   Pierced  → full raw damage (shields bypassed)
    //   Held     → raw damage minus shield mitigation
    final actualDamage = shieldPierced
        ? max(_kMinDamage, rawDamage)
        : max(_kMinDamage, rawDamage - (defenderShield * 0.15));

    return _AttackResult(
      rawDamage: rawDamage,
      actualDamage: actualDamage,
      shieldPierced: shieldPierced,
    );
  }
}
