import 'package:cloud_firestore/cloud_firestore.dart';

/// A shared community megastructure that all players contribute to.
/// Stored at `coop_projects/{project_id}`.
class CoopProjectModel {
  final String projectId;
  final String title;

  /// Total resources required to complete the project.
  final Map<String, int> targetResources;

  /// Resources donated so far (incremented by server via FieldValue.increment).
  final Map<String, int> currentResources;

  /// List of player UIDs who have contributed at least once.
  final List<String> contributorsList;

  const CoopProjectModel({
    required this.projectId,
    required this.title,
    required this.targetResources,
    required this.currentResources,
    required this.contributorsList,
  });

  // ─── Default Project ───────────────────────────────────────────────────────

  static CoopProjectModel placeholder() => CoopProjectModel(
        projectId: 'megastructure_alpha',
        title: 'Dyson Sphere Prototype — Sector 7',
        targetResources: {'credits': 50000, 'alloys': 30000, 'fuel': 20000},
        currentResources: {'credits': 0, 'alloys': 0, 'fuel': 0},
        contributorsList: [],
      );

  // ─── Firestore Serialization ───────────────────────────────────────────────

  factory CoopProjectModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return CoopProjectModel(
      projectId: doc.id,
      title: data['title'] as String? ?? 'Unnamed Project',
      targetResources:
          Map<String, int>.from(data['target_resources'] as Map? ?? {}),
      currentResources:
          Map<String, int>.from(data['current_resources'] as Map? ?? {}),
      contributorsList:
          List<String>.from(data['contributors_list'] as List? ?? []),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'title': title,
        'target_resources': targetResources,
        'current_resources': currentResources,
        'contributors_list': contributorsList,
      };

  // ─── Computed Progress ─────────────────────────────────────────────────────

  /// Overall progress as a fraction [0.0 – 1.0], averaged across all resources.
  double get overallProgress {
    if (targetResources.isEmpty) return 0.0;
    double totalTarget = 0;
    double totalCurrent = 0;
    for (final key in targetResources.keys) {
      final target = targetResources[key]!;
      final current = (currentResources[key] ?? 0).clamp(0, target);
      totalTarget += target;
      totalCurrent += current;
    }
    return totalTarget == 0 ? 0.0 : (totalCurrent / totalTarget).clamp(0.0, 1.0);
  }

  /// Per-resource progress fraction [0.0 – 1.0].
  double progressForResource(String resource) {
    final target = targetResources[resource] ?? 0;
    if (target == 0) return 0.0;
    final current = currentResources[resource] ?? 0;
    return (current / target).clamp(0.0, 1.0);
  }

  /// Remaining units for a given resource.
  int remainingForResource(String resource) {
    final target = targetResources[resource] ?? 0;
    final current = currentResources[resource] ?? 0;
    return (target - current).clamp(0, target);
  }

  bool get isComplete => overallProgress >= 1.0;

  int get contributorCount => contributorsList.length;

  double get progressPercent => overallProgress * 100;

  // ─── Helpers ───────────────────────────────────────────────────────────────

  CoopProjectModel copyWith({
    String? projectId,
    String? title,
    Map<String, int>? targetResources,
    Map<String, int>? currentResources,
    List<String>? contributorsList,
  }) {
    return CoopProjectModel(
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      targetResources: targetResources ?? this.targetResources,
      currentResources: currentResources ?? this.currentResources,
      contributorsList: contributorsList ?? this.contributorsList,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CoopProjectModel &&
          runtimeType == other.runtimeType &&
          projectId == other.projectId;

  @override
  int get hashCode => projectId.hashCode;

  @override
  String toString() =>
      'CoopProjectModel(id: $projectId, title: $title, '
      'progress: ${(overallProgress * 100).toStringAsFixed(1)}%)';
}
