# Galaxy Fleet Executive

**Co-Op Micro-Strategy Simulation** built with Flutter & Firebase.

---

## Project Structure

```
lib/
├── main.dart                    # Entry point — Firebase init, ProviderScope
├── app.dart                     # Root widget, go_router shell, bottom nav
├── firebase_options.dart        # Firebase config (replace via flutterfire configure)
│
├── models/
│   ├── player_model.dart        # Player state (credits, alloys, fuel, level)
│   ├── mission_model.dart       # Fleet mission + status enum + timer helpers
│   └── coop_project_model.dart  # Shared megastructure project + progress
│
├── services/
│   └── firebase_service.dart    # All Firestore / Auth operations (transactions,
│                                #   server timestamps, FieldValue.increment)
│
├── providers/
│   ├── game_state_provider.dart # Player stream, dispatch/claim notifiers
│   └── coop_project_provider.dart # Co-op project stream + contribution notifier
│
├── screens/
│   ├── dashboard_screen.dart    # Resource overview + active mission timers
│   ├── logistics_screen.dart    # Mission catalog with dispatch buttons
│   └── hub_screen.dart          # Megastructure progress + contribution sliders
│
├── widgets/
│   ├── countdown_timer_widget.dart  # Self-ticking progress bar + CLAIM badge
│   ├── resource_chip_widget.dart    # Chip and row for credits/alloys/fuel
│   └── section_header_widget.dart  # Headings, dividers, loaders, error cards
│
└── theme/
    └── app_theme.dart           # Sci-fi dark theme — Orbitron + Exo fonts
```

---

## Quick Start

### 1. Prerequisites

- Flutter SDK ≥ 3.3.0 — [install guide](https://docs.flutter.dev/get-started/install)
- Firebase CLI — `npm install -g firebase-tools`
- FlutterFire CLI — `dart pub global activate flutterfire_cli`

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Connect Firebase

Create a Firebase project at <https://console.firebase.google.com>, then:

```bash
flutterfire configure
```

This regenerates `lib/firebase_options.dart` with your real project values.

Enable in the Firebase console:
- **Authentication** → Anonymous sign-in
- **Firestore Database** → Start in test mode (add security rules before production)

### 4. Run

```bash
flutter run
```

### 5. Seed sample data

On first launch the Logistics screen shows an **empty catalog**. Tap  
**"SEED SAMPLE DATA"** to populate the Firestore mission catalog and the  
default co-op project (`megastructure_alpha`).

---

## Architecture Decisions

| Concern | Solution |
|---|---|
| State management | Riverpod 2 (`StreamProvider`, `AsyncNotifier`) |
| Navigation | go_router (declarative, deep-link ready) |
| Real-time sync | Firestore `snapshots()` streams |
| Anti-cheat timestamps | `FieldValue.serverTimestamp()` written on dispatch; server-side elapsed check in claim transaction |
| Resource atomicity | `runTransaction` for dispatch, claim, and contribution |
| Concurrent contribution safety | `FieldValue.increment` on co-op resource fields |

---

## Firestore Schema

```
players/{uid}
  username, credits, alloys, fuel, current_level

  missions/{missionId}          ← subcollection
    title, duration_seconds, start_time (server timestamp),
    resource_cost, resource_reward, status

mission_catalog/{id}
  title, duration_seconds, resource_cost, resource_reward, status

coop_projects/{projectId}
  title, target_resources, current_resources, contributors_list
```

---

## Next Steps

- Add Firebase Security Rules to enforce server-side resource validation
- Implement Cloud Functions for tamper-proof mission completion
- Add push notifications for mission completion (FCM)
- Add player leaderboard using Firestore aggregate queries
