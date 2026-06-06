import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a single player's persistent game state stored in Firestore
/// at `players/{uid}`.
class PlayerModel {
  final String id;
  final String username;
  final int credits;
  final int alloys;
  final int fuel;
  final int currentLevel;

  const PlayerModel({
    required this.id,
    required this.username,
    required this.credits,
    required this.alloys,
    required this.fuel,
    required this.currentLevel,
  });

  // ─── Default / Empty ───────────────────────────────────────────────────────

  static PlayerModel empty(String id) => PlayerModel(
        id: id,
        username: 'Commander',
        credits: 2000,
        alloys: 1000,
        fuel: 500,
        currentLevel: 1,
      );

  // ─── Firestore Serialization ───────────────────────────────────────────────

  factory PlayerModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return PlayerModel(
      id: doc.id,
      username: data['username'] as String? ?? 'Commander',
      credits: data['credits'] as int? ?? 2000,
      alloys: data['alloys'] as int? ?? 1000,
      fuel: data['fuel'] as int? ?? 500,
      currentLevel: data['current_level'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'username': username,
        'credits': credits,
        'alloys': alloys,
        'fuel': fuel,
        'current_level': currentLevel,
      };

  // ─── Helpers ───────────────────────────────────────────────────────────────

  /// Returns true when the player has enough of every resource listed in [cost].
  bool canAfford(Map<String, int> cost) {
    return credits >= (cost['credits'] ?? 0) &&
        alloys >= (cost['alloys'] ?? 0) &&
        fuel >= (cost['fuel'] ?? 0);
  }

  PlayerModel copyWith({
    String? id,
    String? username,
    int? credits,
    int? alloys,
    int? fuel,
    int? currentLevel,
  }) {
    return PlayerModel(
      id: id ?? this.id,
      username: username ?? this.username,
      credits: credits ?? this.credits,
      alloys: alloys ?? this.alloys,
      fuel: fuel ?? this.fuel,
      currentLevel: currentLevel ?? this.currentLevel,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlayerModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          credits == other.credits &&
          alloys == other.alloys &&
          fuel == other.fuel &&
          currentLevel == other.currentLevel;

  @override
  int get hashCode => Object.hash(id, credits, alloys, fuel, currentLevel);

  @override
  String toString() =>
      'PlayerModel(id: $id, username: $username, credits: $credits, '
      'alloys: $alloys, fuel: $fuel, level: $currentLevel)';
}
