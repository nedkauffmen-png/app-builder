import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/player_model.dart';
import '../models/mission_model.dart';
import '../models/coop_project_model.dart';

/// All Firestore / Auth operations are centralised here.
/// The class is injected via Riverpod so it can be replaced with a fake in tests.
class FirebaseService {
  static const String _players = 'players';
  static const String _missionCatalog = 'mission_catalog';
  static const String _coopProjects = 'coop_projects';
  static const String _missionsSubcol = 'missions';

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  FirebaseService({FirebaseFirestore? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  // ─── Auth ──────────────────────────────────────────────────────────────────

  User? get currentUser => _auth.currentUser;
  String? get currentUserId => _auth.currentUser?.uid;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Signs in anonymously and creates a player document if this is the first visit.
  Future<String> signInAndInit(String username) async {
    UserCredential cred;
    if (_auth.currentUser != null) {
      cred = await _auth.signInAnonymously();
    } else {
      cred = await _auth.signInAnonymously();
    }
    final uid = cred.user!.uid;
    final playerRef = _db.collection(_players).doc(uid);
    final snap = await playerRef.get();
    if (!snap.exists) {
      await playerRef.set(PlayerModel.empty(uid).copyWith(username: username).toFirestore());
    }
    return uid;
  }

  // ─── Player ────────────────────────────────────────────────────────────────

  Stream<PlayerModel> playerStream(String playerId) {
    return _db
        .collection(_players)
        .doc(playerId)
        .snapshots()
        .map((snap) => PlayerModel.fromFirestore(snap));
  }

  Future<PlayerModel?> getPlayer(String playerId) async {
    final snap = await _db.collection(_players).doc(playerId).get();
    if (!snap.exists) return null;
    return PlayerModel.fromFirestore(snap);
  }

  // ─── Mission Catalog (global, read-only for clients) ──────────────────────

  Stream<List<MissionModel>> missionCatalogStream() {
    return _db
        .collection(_missionCatalog)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => MissionModel.fromFirestore(doc))
              .toList(),
        );
  }

  // ─── Player Missions (subcollection) ──────────────────────────────────────

  CollectionReference<Map<String, dynamic>> _playerMissions(String playerId) =>
      _db.collection(_players).doc(playerId).collection(_missionsSubcol);

  Stream<List<MissionModel>> activeMissionsStream(String playerId) {
    return _playerMissions(playerId)
        .where('status', whereIn: ['active', 'pending'])
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => MissionModel.fromFirestore(doc))
              .toList(),
        );
  }

  Stream<List<MissionModel>> completedMissionsStream(String playerId) {
    return _playerMissions(playerId)
        .where('status', isEqualTo: 'completed')
        .orderBy('start_time', descending: true)
        .limit(20)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => MissionModel.fromFirestore(doc))
              .toList(),
        );
  }

  // ─── Dispatch Fleet (anti-cheat via server timestamp) ─────────────────────

  /// Deducts resources from the player and creates an active mission document
  /// whose `start_time` is set by the Firestore server, not the client.
  /// A Firestore transaction guarantees atomicity and prevents race conditions.
  Future<void> dispatchMission({
    required String playerId,
    required MissionModel mission,
  }) async {
    await _db.runTransaction((tx) async {
      final playerRef = _db.collection(_players).doc(playerId);
      final missionRef = _playerMissions(playerId).doc(mission.id);

      // Read current state inside the transaction for consistency.
      final playerSnap = await tx.get(playerRef);
      final pData = playerSnap.data()!;

      final currentCredits = pData['credits'] as int;
      final currentAlloys = pData['alloys'] as int;
      final currentFuel = pData['fuel'] as int;

      final costCredits = mission.resourceCost['credits'] ?? 0;
      final costAlloys = mission.resourceCost['alloys'] ?? 0;
      final costFuel = mission.resourceCost['fuel'] ?? 0;

      if (currentCredits < costCredits ||
          currentAlloys < costAlloys ||
          currentFuel < costFuel) {
        throw Exception(
          'Insufficient resources. Required: $costCredits cr, $costAlloys al, $costFuel fu.',
        );
      }

      // Check the mission isn't already active.
      final missionSnap = await tx.get(missionRef);
      if (missionSnap.exists &&
          (missionSnap.data()!['status'] as String?) == 'active') {
        throw Exception('This mission is already underway.');
      }

      // Deduct cost.
      tx.update(playerRef, {
        'credits': currentCredits - costCredits,
        'alloys': currentAlloys - costAlloys,
        'fuel': currentFuel - costFuel,
      });

      // Write mission with SERVER timestamp — the client cannot forge this.
      tx.set(missionRef, {
        'title': mission.title,
        'duration_seconds': mission.durationSeconds,
        'start_time': FieldValue.serverTimestamp(),
        'resource_cost': mission.resourceCost,
        'resource_reward': mission.resourceReward,
        'status': 'active',
      });
    });
  }

  // ─── Claim Mission (server-timestamp validation) ───────────────────────────

  /// Reads the server-written `start_time` inside a transaction to verify that
  /// enough real time has elapsed before awarding rewards.
  Future<void> claimMission({
    required String playerId,
    required MissionModel mission,
  }) async {
    await _db.runTransaction((tx) async {
      final playerRef = _db.collection(_players).doc(playerId);
      final missionRef = _playerMissions(playerId).doc(mission.id);

      final missionSnap = await tx.get(missionRef);
      if (!missionSnap.exists) throw Exception('Mission record not found.');

      final mData = missionSnap.data()!;
      final startTs = mData['start_time'] as Timestamp?;
      if (startTs == null) throw Exception('Mission has no start timestamp.');

      final status = mData['status'] as String? ?? '';
      if (status == 'completed') throw Exception('Mission already claimed.');
      if (status != 'active') throw Exception('Mission is not active.');

      // Compare against Timestamp.now() — still server-derived on write.
      // For stricter anti-cheat, enforce this in Firebase Security Rules or
      // a Cloud Function using admin.firestore.FieldValue.serverTimestamp().
      final elapsedSeconds =
          Timestamp.now().toDate().difference(startTs.toDate()).inSeconds;

      if (elapsedSeconds < (mData['duration_seconds'] as int)) {
        final remaining = (mData['duration_seconds'] as int) - elapsedSeconds;
        throw Exception('Mission not yet complete. $remaining seconds remaining.');
      }

      final playerSnap = await tx.get(playerRef);
      final pData = playerSnap.data()!;
      final rewardCredits = mission.resourceReward['credits'] ?? 0;
      final rewardAlloys = mission.resourceReward['alloys'] ?? 0;
      final rewardFuel = mission.resourceReward['fuel'] ?? 0;

      tx.update(playerRef, {
        'credits': (pData['credits'] as int) + rewardCredits,
        'alloys': (pData['alloys'] as int) + rewardAlloys,
        'fuel': (pData['fuel'] as int) + rewardFuel,
      });

      tx.update(missionRef, {'status': 'completed'});
    });
  }

  // ─── Co-Op Project ─────────────────────────────────────────────────────────

  Stream<CoopProjectModel> coopProjectStream(String projectId) {
    return _db
        .collection(_coopProjects)
        .doc(projectId)
        .snapshots()
        .map((snap) => CoopProjectModel.fromFirestore(snap));
  }

  /// Atomically deducts resources from the player and increments the
  /// co-op project counters. Uses FieldValue.increment to avoid overwrite races.
  Future<void> contributeToProject({
    required String playerId,
    required String projectId,
    required Map<String, int> contribution,
  }) async {
    final totalContrib =
        contribution.values.fold(0, (sum, v) => sum + v.clamp(0, 999999));
    if (totalContrib == 0) {
      throw Exception('Contribution must be greater than zero.');
    }

    await _db.runTransaction((tx) async {
      final playerRef = _db.collection(_players).doc(playerId);
      final projectRef = _db.collection(_coopProjects).doc(projectId);

      final playerSnap = await tx.get(playerRef);
      final pData = playerSnap.data()!;

      final c = contribution['credits'] ?? 0;
      final a = contribution['alloys'] ?? 0;
      final f = contribution['fuel'] ?? 0;

      if ((pData['credits'] as int) < c ||
          (pData['alloys'] as int) < a ||
          (pData['fuel'] as int) < f) {
        throw Exception('Insufficient resources for this contribution.');
      }

      tx.update(playerRef, {
        'credits': FieldValue.increment(-c),
        'alloys': FieldValue.increment(-a),
        'fuel': FieldValue.increment(-f),
      });

      final projectUpdate = <String, dynamic>{
        'contributors_list': FieldValue.arrayUnion([playerId]),
      };
      if (c > 0) {
        projectUpdate['current_resources.credits'] = FieldValue.increment(c);
      }
      if (a > 0) {
        projectUpdate['current_resources.alloys'] = FieldValue.increment(a);
      }
      if (f > 0) {
        projectUpdate['current_resources.fuel'] = FieldValue.increment(f);
      }

      tx.update(projectRef, projectUpdate);
    });
  }

  // ─── Seed Sample Data (dev / first-launch only) ───────────────────────────

  /// Populates the mission catalog and the default co-op project.
  /// Guard with a one-time flag or an admin panel in production.
  Future<void> seedSampleData() async {
    final batch = _db.batch();

    final sampleMissions = [
      {
        'title': 'Asteroid Belt Mining Run',
        'duration_seconds': 120,
        'start_time': null,
        'resource_cost': {'credits': 150, 'alloys': 0, 'fuel': 60},
        'resource_reward': {'credits': 0, 'alloys': 400, 'fuel': 0},
        'status': 'pending',
      },
      {
        'title': 'Deep Space Fuel Harvest',
        'duration_seconds': 300,
        'start_time': null,
        'resource_cost': {'credits': 200, 'alloys': 50, 'fuel': 0},
        'resource_reward': {'credits': 0, 'alloys': 0, 'fuel': 600},
        'status': 'pending',
      },
      {
        'title': 'Trade Convoy Escort',
        'duration_seconds': 600,
        'start_time': null,
        'resource_cost': {'credits': 0, 'alloys': 100, 'fuel': 120},
        'resource_reward': {'credits': 800, 'alloys': 0, 'fuel': 0},
        'status': 'pending',
      },
      {
        'title': 'Hull Repair at Waystation',
        'duration_seconds': 60,
        'start_time': null,
        'resource_cost': {'credits': 100, 'alloys': 200, 'fuel': 0},
        'resource_reward': {'credits': 50, 'alloys': 50, 'fuel': 0},
        'status': 'pending',
      },
      {
        'title': 'Wormhole Survey Expedition',
        'duration_seconds': 1800,
        'start_time': null,
        'resource_cost': {'credits': 500, 'alloys': 200, 'fuel': 350},
        'resource_reward': {'credits': 1500, 'alloys': 600, 'fuel': 400},
        'status': 'pending',
      },
    ];

    for (final m in sampleMissions) {
      batch.set(_db.collection(_missionCatalog).doc(), m);
    }

    // Default co-op project.
    batch.set(
      _db.collection(_coopProjects).doc('megastructure_alpha'),
      {
        'title': 'Dyson Sphere Prototype — Sector 7',
        'target_resources': {'credits': 50000, 'alloys': 30000, 'fuel': 20000},
        'current_resources': {'credits': 0, 'alloys': 0, 'fuel': 0},
        'contributors_list': [],
      },
    );

    await batch.commit();
  }

  // ─── Combat Loot Payout ───────────────────────────────────────────────────

  /// Atomically adds combat salvage rewards to the player's resource counts.
  /// Uses [FieldValue.increment] to avoid overwrite races with other write paths.
  Future<void> addResources(
    String playerId,
    Map<String, int> resources,
  ) async {
    final credits = resources['credits'] ?? 0;
    final alloys = resources['alloys'] ?? 0;
    final fuel = resources['fuel'] ?? 0;

    if (credits == 0 && alloys == 0 && fuel == 0) return;

    final updates = <String, dynamic>{};
    if (credits != 0) updates['credits'] = FieldValue.increment(credits);
    if (alloys != 0) updates['alloys'] = FieldValue.increment(alloys);
    if (fuel != 0) updates['fuel'] = FieldValue.increment(fuel);

    await _db.collection(_players).doc(playerId).update(updates);
  }
}
