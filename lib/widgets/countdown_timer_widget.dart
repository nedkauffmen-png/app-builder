import 'dart:async';
import 'package:flutter/material.dart';
import '../models/mission_model.dart';
import '../theme/app_theme.dart';

/// Self-contained countdown widget that rebuilds every second.
/// Shows a linear progress bar, time label, and a "CLAIM" badge when done.
class CountdownTimerWidget extends StatefulWidget {
  final MissionModel mission;
  final VoidCallback? onClaim;

  const CountdownTimerWidget({
    required this.mission,
    this.onClaim,
    super.key,
  });

  @override
  State<CountdownTimerWidget> createState() => _CountdownTimerWidgetState();
}

class _CountdownTimerWidgetState extends State<CountdownTimerWidget> {
  late Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mission = widget.mission;
    final progress = mission.progress;
    final isReady = mission.isTimerElapsed;
    final label = mission.remainingTimeLabel;

    final barColor = isReady
        ? AppTheme.accentGreen
        : progress > 0.75
            ? AppTheme.accentAmber
            : AppTheme.accentCyan;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Time label + claim badge
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isReady ? AppTheme.accentGreen : AppTheme.textSecondary,
                fontSize: 11,
                fontWeight:
                    isReady ? FontWeight.bold : FontWeight.normal,
                letterSpacing: 1,
              ),
            ),
            if (isReady && widget.onClaim != null)
              GestureDetector(
                onTap: widget.onClaim,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.accentGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                        color: AppTheme.accentGreen.withValues(alpha: 0.6)),
                  ),
                  child: Text(
                    'CLAIM',
                    style: TextStyle(
                      color: AppTheme.accentGreen,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        // Progress bar
        LayoutBuilder(builder: (context, constraints) {
          return Stack(
            children: [
              Container(
                height: 6,
                width: constraints.maxWidth,
                decoration: BoxDecoration(
                  color: AppTheme.bgCardBorder,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 6,
                width: constraints.maxWidth * progress,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isReady
                        ? [AppTheme.accentGreen, AppTheme.accentGreen]
                        : [barColor.withValues(alpha: 0.7), barColor],
                  ),
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: [
                    BoxShadow(
                      color: barColor.withValues(alpha: 0.4),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ],
    );
  }
}
