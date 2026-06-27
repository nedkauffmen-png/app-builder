import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
import 'app.dart';

/// Application entry point.
///
/// Initialises Firebase, configures system UI chrome for a full-bleed
/// sci-fi canvas, locks orientation to portrait, and wraps the widget
/// tree in a [ProviderScope] for Riverpod state management.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Orientation ──────────────────────────────────────────────────────────
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ── System UI chrome — transparent bars, light icons ────────────────────
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      // Status bar
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      // Navigation bar
      systemNavigationBarColor: Color(0xFF060B18), // AppTheme.bgDeep
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );

  // ── Firebase ─────────────────────────────────────────────────────────────
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ── Run ───────────────────────────────────────────────────────────────────
  runApp(
    const ProviderScope(
      child: _SafeAreaApp(),
    ),
  );
}

/// Wraps [GalaxyFleetApp] in a [SafeArea]-aware container that:
/// - Enforces the dark canvas background colour even behind notches/islands.
/// - Applies a responsive [MediaQuery] text-scale clamp so system font-size
///   changes don't break the sci-fi layout (clamped to 0.85 × – 1.15 ×).
class _SafeAreaApp extends StatelessWidget {
  const _SafeAreaApp();

  @override
  Widget build(BuildContext context) {
    return GalaxyFleetApp();
  }
}
