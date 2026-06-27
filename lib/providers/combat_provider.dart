import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/blueprint_model.dart';
import '../models/sector_model.dart';

// ─── Blueprint Selection ───────────────────────────────────────────────────

/// All available ship blueprints (static catalog — swap for Firestore stream
/// in production if dynamic blueprint unlocks are needed).
final allBlueprintsProvider = Provider<List<BlueprintModel>>(
  (_) => BlueprintModel.catalog,
);

/// The blueprint the player has chosen as their active fleet for combat.
final selectedBlueprintProvider =
    StateProvider<BlueprintModel>((ref) => BlueprintModel.defaultBlueprint);

// ─── Sector Data ───────────────────────────────────────────────────────────

/// Full galaxy sector list (static catalog — extend with Firestore for
/// server-managed event sectors and seasonal content).
final allSectorsProvider = Provider<List<SectorModel>>(
  (_) => SectorModel.galaxyMap,
);

/// The sector the player has selected to engage on the Galaxy Map.
final selectedSectorProvider = StateProvider<SectorModel?>((_) => null);

// ─── Combat Active Flag ────────────────────────────────────────────────────

/// True while a combat session is running (prevents accidental back navigation).
final combatActiveProvider = StateProvider<bool>((_) => false);
