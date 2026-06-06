import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firebase_service.dart';
import '../models/player_model.dart';
import '../models/mission_model.dart';

// ─── Service Provider ──────────────────────────────────────────────────────

final firebaseServiceProvider = Provider<FirebaseService>(
  (ref) => FirebaseService(),
);

// ─── Auth State ────────────────────────────────────────────────────────────

/// Emits the current Firebase UID, or null when signed out.
final authStateProvider = StreamProvider<String?>((ref) {
  final service = ref.watch(firebaseServiceProvider);
  return service.authStateChanges.map((user) => user?.uid);
});

// ─── Player Stream ─────────────────────────────────────────────────────────

/// Streams the authenticated player's document in real-time.
final playerProvider = StreamProvider<PlayerModel?>((ref) {
  final uid = ref.watch(authStateProvider).valueOrNull;
  if (uid == null) return const Stream.empty();
  final service = ref.watch(firebaseServiceProvider);
  return service.playerStream(uid);
});

// ─── Active Missions Stream ────────────────────────────────────────────────

final activeMissionsProvider = StreamProvider<List<MissionModel>>((ref) {
  final uid = ref.watch(authStateProvider).valueOrNull;
  if (uid == null) return const Stream.empty();
  final service = ref.watch(firebaseServiceProvider);
  return service.activeMissionsStream(uid);
});

// ─── Mission Catalog Stream ────────────────────────────────────────────────

final missionCatalogProvider = StreamProvider<List<MissionModel>>((ref) {
  final service = ref.watch(firebaseServiceProvider);
  return service.missionCatalogStream();
});

// ─── Game Actions (Dispatch / Claim) ──────────────────────────────────────

/// Notifier that exposes game-play write operations.
/// UI calls methods on this notifier; Firestore streams update the UI reactively.
class GameStateNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  FirebaseService get _svc => ref.read(firebaseServiceProvider);

  String? get _uid => ref.read(authStateProvider).valueOrNull;

  // ─── Sign In ─────────────────────────────────────────────────────────────

  Future<void> signIn({String username = 'Commander'}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _svc.signInAndInit(username),
    );
  }

  // ─── Dispatch Mission ────────────────────────────────────────────────────

  /// Dispatches a fleet on [mission]. Uses a Firestore transaction so that
  /// resource deduction and the server-written start_time are atomic.
  Future<void> dispatchMission(MissionModel mission) async {
    final uid = _uid;
    if (uid == null) throw Exception('Not signed in.');
    final player = ref.read(playerProvider).valueOrNull;
    if (player == null) throw Exception('Player data not loaded.');
    if (!player.canAfford(mission.resourceCost)) {
      throw Exception('Insufficient resources.');
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _svc.dispatchMission(playerId: uid, mission: mission),
    );
  }

  // ─── Claim Mission ───────────────────────────────────────────────────────

  /// Claims rewards for a completed mission. The server timestamp is validated
  /// inside the Firestore transaction to prevent time-cheat exploits.
  Future<void> claimMission(MissionModel mission) async {
    final uid = _uid;
    if (uid == null) throw Exception('Not signed in.');

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _svc.claimMission(playerId: uid, mission: mission),
    );
  }

  // ─── Seed Data ───────────────────────────────────────────────────────────

  Future<void> seedSampleData() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _svc.seedSampleData());
  }

  // ─── Combat Loot ─────────────────────────────────────────────────────────

  /// Awards combat salvage to the player after a successful battle.
  Future<void> claimCombatLoot(Map<String, int> loot) async {
    final uid = _uid;
    if (uid == null) throw Exception('Not signed in.');
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _svc.addResources(uid, loot));
  }
}

final gameStateProvider =
    AsyncNotifierProvider<GameStateNotifier, void>(GameStateNotifier.new);
