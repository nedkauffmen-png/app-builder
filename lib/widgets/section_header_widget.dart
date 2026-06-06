import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

/// A styled section header used across all screens.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const SectionHeader({
    required this.title,
    this.subtitle,
    this.trailing,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Accent line
          Container(
            width: 3,
            height: 18,
            decoration: BoxDecoration(
              gradient: AppTheme.cyanGradient,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: GoogleFonts.orbitron(
                    color: AppTheme.accentCyan,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 11,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// A horizontal divider styled for the sci-fi theme.
class ScifiDivider extends StatelessWidget {
  const ScifiDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 1,
          color: AppTheme.accentCyan.withValues(alpha: 0.6),
        ),
        Expanded(
          child: Container(height: 1, color: AppTheme.bgCardBorder),
        ),
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.accentCyan.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}

/// Full-screen loading indicator with optional message.
class ScifiLoader extends StatelessWidget {
  final String? message;

  const ScifiLoader({this.message, super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor:
                  const AlwaysStoppedAnimation(AppTheme.accentCyan),
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                letterSpacing: 1,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Inline error card.
class ScifiErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ScifiErrorCard({required this.message, this.onRetry, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glowBorderDecoration(AppTheme.accentRed),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: AppTheme.accentRed, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                  color: AppTheme.textPrimary, fontSize: 13),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: const Text('RETRY',
                  style: TextStyle(
                      color: AppTheme.accentCyan,
                      fontSize: 11,
                      letterSpacing: 1)),
            ),
        ],
      ),
    );
  }
}
