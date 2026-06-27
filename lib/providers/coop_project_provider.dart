import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firebase_service.dart';
import '../models/coop_project_model.dart';
import 'game_state_provider.dart';

// ─── Co-Op Project Stream ──────────────────────────────────────────────────

/// Streams the active co-op megastructure project in real-time.
final coopProjectProvider = StreamProvider<CoopProjectModel?>((ref) {
  final service = ref.watch(firebaseServiceProvider);
  // Default project ID; replace with dynamic project selection as needed.
  return service
      .coopProjectStream('megastructure_alpha')
      .handleError((_) => null);
});

// ─── Contribution Notifier ─────────────────────────────────────────────────

/// Holds the slider values for the contribution UI before the player commits.
class ContributionState {
  final int credits;
  final int alloys;
  final int fuel;

  const ContributionState({
    this.credits = 0,
    this.alloys = 0,
    this.fuel = 0,
  });

  ContributionState copyWith({int? credits, int? alloys, int? fuel}) =>
      ContributionState(
        credits: credits ?? this.credits,
        alloys: alloys ?? this.alloys,
        fuel: fuel ?? this.fuel,
      );

  Map<String, int> toMap() => {
        'credits': credits,
        'alloys': alloys,
        'fuel': fuel,
      };

  bool get isEmpty => credits == 0 && alloys == 0 && fuel == 0;

  int get total => credits + alloys + fuel;
}

class ContributionNotifier extends Notifier<ContributionState> {
  @override
  ContributionState build() => const ContributionState();

  void setCredits(int v) => state = state.copyWith(credits: v);
  void setAlloys(int v) => state = state.copyWith(alloys: v);
  void setFuel(int v) => state = state.copyWith(fuel: v);
  void reset() => state = const ContributionState();
}

final contributionProvider =
    NotifierProvider<ContributionNotifier, ContributionState>(
  ContributionNotifier.new,
);

// ─── Contribute Action ─────────────────────────────────────────────────────

class CoopContributeNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  FirebaseService get _svc => ref.read(firebaseServiceProvider);
  String? get _uid => ref.read(authStateProvider).valueOrNull;

  Future<void> contribute({
    required String projectId,
    required Map<String, int> contribution,
  }) async {
    final uid = _uid;
    if (uid == null) throw Exception('Not signed in.');

    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _svc.contributeToProject(
        playerId: uid,
        projectId: projectId,
        contribution: contribution,
      ),
    );

    if (!state.hasError) {
      ref.read(contributionProvider.notifier).reset();
    }
  }
}

final coopContributeProvider =
    AsyncNotifierProvider<CoopContributeNotifier, void>(
  CoopContributeNotifier.new,
);
