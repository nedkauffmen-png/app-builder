import 'package:cloud_firestore/cloud_firestore.dart';

/// Lifecycle of a fleet mission.
enum MissionStatus { pending, active, completed }

/// Represents a single fleet mission, either from the global catalog
/// (`mission_catalog/{id}`) or a player's personal copy
/// (`players/{uid}/missions/{id}`).
class MissionModel {
  final String id;
  final String title;

  /// Total mission duration in seconds.
  final int durationSeconds;

  /// Server-written start time (FieldValue.serverTimestamp). Null when pending.
  final DateTime? startTime;

  /// Resource cost paid when dispatching. Keys: 'credits', 'alloys', 'fuel'.
  final Map<String, int> resourceCost;

  /// Resource reward collected on claim. Same key set as [resourceCost].
  final Map<String, int> resourceReward;

  final MissionStatus status;

  const MissionModel({
    required this.id,
    required this.title,
    required this.durationSeconds,
    this.startTime,
    required this.resourceCost,
    required this.resourceReward,
    required this.status,
  });

  // ─── Firestore Serialization ───────────────────────────────────────────────

  factory MissionModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    final startTs = data['start_time'] as Timestamp?;

    return MissionModel(
      id: doc.id,
      title: data['title'] as String? ?? 'Unknown Mission',
      durationSeconds: data['duration_seconds'] as int? ?? 60,
      startTime: startTs?.toDate(),
      resourceCost:
          Map<String, int>.from(data['resource_cost'] as Map? ?? {}),
      resourceReward:
          Map<String, int>.from(data['resource_reward'] as Map? ?? {}),
      status: _parseStatus(data['status'] as String? ?? 'pending'),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'title': title,
        'duration_seconds': durationSeconds,
        'start_time':
            startTime != null ? Timestamp.fromDate(startTime!) : null,
        'resource_cost': resourceCost,
        'resource_reward': resourceReward,
        'status': status.name,
      };

  // ─── Computed Getters ──────────────────────────────────────────────────────

  /// True if the server-set timer has elapsed (client-side estimate).
  bool get isTimerElapsed {
    if (status != MissionStatus.active || startTime == null) return false;
    final elapsed = DateTime.now().difference(startTime!).inSeconds;
    return elapsed >= durationSeconds;
  }

  /// Remaining duration. Returns zero when complete.
  Duration get remainingTime {
    if (startTime == null || status != MissionStatus.active) {
      return Duration(seconds: durationSeconds);
    }
    final elapsed = DateTime.now().difference(startTime!);
    final remaining = Duration(seconds: durationSeconds) - elapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Progress fraction [0.0 – 1.0] for the progress bar.
  double get progress {
    if (startTime == null || status != MissionStatus.active) return 0.0;
    final elapsed = DateTime.now().difference(startTime!).inSeconds;
    return (elapsed / durationSeconds).clamp(0.0, 1.0);
  }

  /// Human-friendly display of the remaining time.
  String get remainingTimeLabel {
    final d = remainingTime;
    if (d == Duration.zero) return 'READY TO CLAIM';
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return d.inHours > 0 ? '${d.inHours}h $m m' : '$m:$s';
  }

  // ─── Helpers ───────────────────────────────────────────────────────────────

  static MissionStatus _parseStatus(String s) => switch (s) {
        'active' => MissionStatus.active,
        'completed' => MissionStatus.completed,
        _ => MissionStatus.pending,
      };

  MissionModel copyWith({
    String? id,
    String? title,
    int? durationSeconds,
    DateTime? startTime,
    Map<String, int>? resourceCost,
    Map<String, int>? resourceReward,
    MissionStatus? status,
  }) {
    return MissionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      startTime: startTime ?? this.startTime,
      resourceCost: resourceCost ?? this.resourceCost,
      resourceReward: resourceReward ?? this.resourceReward,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MissionModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          status == other.status;

  @override
  int get hashCode => Object.hash(id, status);

  @override
  String toString() =>
      'MissionModel(id: $id, title: $title, status: ${status.name})';
}
