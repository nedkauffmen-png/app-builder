import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  // ── Entrance fade-in ──────────────────────────────────────────────────────
  late final AnimationController _entranceCtrl;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideIn;

  // ── CTA button pulse ──────────────────────────────────────────────────────
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseScale;

  // ── Headline glow cycle ───────────────────────────────────────────────────
  late final AnimationController _glowCtrl;
  late final Animation<double> _glowOpacity;

  // ── Star field (generated once) ───────────────────────────────────────────
  late final List<_Star> _stars;

  @override
  void initState() {
    super.initState();

    final rng = math.Random(42);
    _stars = List.generate(
      110,
      (_) => _Star(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        radius: rng.nextDouble() * 1.6 + 0.3,
        opacity: rng.nextDouble() * 0.55 + 0.15,
      ),
    );

    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();

    _fadeIn = CurvedAnimation(
      parent: _entranceCtrl,
      curve: Curves.easeOut,
    );

    _slideIn = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOutCubic));

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _pulseScale = Tween<double>(begin: 1.0, end: 1.045).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _glowOpacity = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _pulseCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppTheme.bgDeep,
      // Extend body behind status-bar for full-bleed hero
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => context.push('/pricing'),
            child: Text(
              'PRICING',
              style: GoogleFonts.exo(
                color: AppTheme.textSecondary,
                fontSize: 12,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // ── Star field background ─────────────────────────────────────────
          Positioned.fill(
            child: CustomPaint(
              painter: _StarFieldPainter(stars: _stars),
            ),
          ),

          // ── Deep-space radial gradient overlay ───────────────────────────
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.25),
                  radius: 1.2,
                  colors: [
                    const Color(0xFF0E2040).withValues(alpha: 0.55),
                    AppTheme.bgDeep.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),

          // ── Decorative grid lines ─────────────────────────────────────────
          Positioned.fill(
            child: CustomPaint(
              painter: _GridLinePainter(),
            ),
          ),

          // ── Main content ──────────────────────────────────────────────────
          SafeArea(
            child: FadeTransition(
              opacity: _fadeIn,
              child: SlideTransition(
                position: _slideIn,
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: size.height -
                          MediaQuery.of(context).padding.top -
                          MediaQuery.of(context).padding.bottom,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(height: size.height * 0.07),

                          // ── Badge ─────────────────────────────────────────
                          _StatusBadge(),

                          const SizedBox(height: 28),

                          // ── Headline ──────────────────────────────────────
                          _AnimatedHeadline(glowOpacity: _glowOpacity),

                          const SizedBox(height: 20),

                          // ── Tagline ───────────────────────────────────────
                          Text(
                            'Command your fleet. Conquer the galaxy.\nBuild the future together.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.exo(
                              color: AppTheme.textSecondary,
                              fontSize: 15,
                              height: 1.6,
                              letterSpacing: 0.3,
                            ),
                          ),

                          const SizedBox(height: 44),

                          // ── Primary CTA ───────────────────────────────────
                          ScaleTransition(
                            scale: _pulseScale,
                            child: _GetStartedButton(
                              onTap: () => context.go('/dashboard'),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // ── Secondary CTA ─────────────────────────────────
                          OutlinedButton(
                            onPressed: () => context.push('/pricing'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.textSecondary,
                              side: BorderSide(
                                color: AppTheme.textMuted
                                    .withValues(alpha: 0.6),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 32, vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              'VIEW PRICING PLANS',
                              style: GoogleFonts.exo(
                                fontSize: 12,
                                letterSpacing: 1.8,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          SizedBox(height: size.height * 0.07),

                          // ── Stats row ─────────────────────────────────────
                          _StatsRow(),

                          const SizedBox(height: 40),

                          // ── Feature highlights ─────────────────────────────
                          _FeatureHighlightGrid(),

                          const SizedBox(height: 48),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Animated Headline ─────────────────────────────────────────────────────

class _AnimatedHeadline extends AnimatedWidget {
  const _AnimatedHeadline({required Animation<double> glowOpacity})
      : super(listenable: glowOpacity);

  Animation<double> get _glow => listenable as Animation<double>;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF00E5FF), Color(0xFF2979FF), Color(0xFF00E5FF)],
            stops: [0.0, 0.5, 1.0],
          ).createShader(bounds),
          child: Text(
            'GALAXY',
            textAlign: TextAlign.center,
            style: GoogleFonts.orbitron(
              fontSize: 46,
              fontWeight: FontWeight.w900,
              letterSpacing: 10,
              height: 1.05,
            ),
          ),
        ),
        // Glow layer
        Opacity(
          opacity: _glow.value * 0.18,
          child: Text(
            'GALAXY',
            textAlign: TextAlign.center,
            style: GoogleFonts.orbitron(
              fontSize: 46,
              fontWeight: FontWeight.w900,
              letterSpacing: 10,
              height: 1.05,
              color: AppTheme.accentCyan,
              shadows: [
                Shadow(
                  color: AppTheme.accentCyan,
                  blurRadius: 32,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFFFFB300), Color(0xFFFF7043), Color(0xFFFFB300)],
            stops: [0.0, 0.5, 1.0],
          ).createShader(bounds),
          child: Text(
            'WAR FIGHTERS',
            textAlign: TextAlign.center,
            style: GoogleFonts.orbitron(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: 6,
              height: 1.1,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Get Started Button ────────────────────────────────────────────────────

class _GetStartedButton extends StatelessWidget {
  final VoidCallback onTap;
  const _GetStartedButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0077AA), Color(0xFF00E5FF), Color(0xFF0077AA)],
            stops: [0.0, 0.5, 1.0],
          ),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: AppTheme.accentCyan.withValues(alpha: 0.35),
              blurRadius: 24,
              spreadRadius: 1,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.rocket_launch_rounded,
                color: Color(0xFF060B18), size: 20),
            const SizedBox(width: 10),
            Text(
              'GET STARTED',
              style: GoogleFonts.orbitron(
                color: const Color(0xFF060B18),
                fontSize: 15,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Status Badge ──────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.accentGreen.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.accentGreen.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
              color: AppTheme.accentGreen,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'FLEET SERVERS ONLINE',
            style: GoogleFonts.exo(
              color: AppTheme.accentGreen,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.8,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Stats Row ─────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: const [
        _StatItem(value: '12K+', label: 'Commanders'),
        _StatDivider(),
        _StatItem(value: '9', label: 'Sectors'),
        _StatDivider(),
        _StatItem(value: '4', label: 'Ship Classes'),
        _StatDivider(),
        _StatItem(value: '∞', label: 'Battles'),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (b) => const LinearGradient(
            colors: [AppTheme.accentCyan, AppTheme.accentBlue],
          ).createShader(b),
          child: Text(
            value,
            style: GoogleFonts.orbitron(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textMuted,
            fontSize: 10,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 32,
        color: AppTheme.bgCardBorder,
      );
}

// ─── Feature Highlight Grid ─────────────────────────────────────────────────

class _FeatureHighlightGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const features = [
      (Icons.shield_rounded, 'Co-Op Alliance',
          'Build megastructures with players worldwide'),
      (Icons.map_rounded, 'Galaxy Map',
          'Conquer 9 sectors across 5 threat tiers'),
      (Icons.bolt_rounded, 'Combat Engine',
          'Math-driven fleet battles with shield-pierce mechanics'),
      (Icons.precision_manufacturing_rounded, 'Ship Yard',
          '4 distinct hull classes from Scout to Dreadnought'),
    ];

    return Column(
      children: [
        Text(
          'COMMAND THE GALAXY',
          style: GoogleFonts.orbitron(
            color: AppTheme.textMuted,
            fontSize: 9,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(
          (features.length / 2).ceil(),
          (row) {
            final i1 = row * 2;
            final i2 = row * 2 + 1;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(child: _FeatureCard(feature: features[i1])),
                  const SizedBox(width: 10),
                  if (i2 < features.length)
                    Expanded(child: _FeatureCard(feature: features[i2]))
                  else
                    const Expanded(child: SizedBox()),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final (IconData, String, String) feature;
  const _FeatureCard({required this.feature});

  @override
  Widget build(BuildContext context) {
    final (icon, title, desc) = feature;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.bgCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.accentCyan.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppTheme.accentCyan, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: GoogleFonts.exo(
              color: AppTheme.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            style: const TextStyle(
              color: AppTheme.textMuted,
              fontSize: 11,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Custom Painters ────────────────────────────────────────────────────────

class _Star {
  final double x, y, radius, opacity;
  const _Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.opacity,
  });
}

class _StarFieldPainter extends CustomPainter {
  final List<_Star> stars;
  const _StarFieldPainter({required this.stars});

  @override
  void paint(Canvas canvas, Size size) {
    for (final star in stars) {
      final paint = Paint()
        ..color =
            Color.fromRGBO(200, 230, 255, star.opacity)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StarFieldPainter old) => false;
}

class _GridLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1B3354).withValues(alpha: 0.3)
      ..strokeWidth = 0.6;

    const spacing = 48.0;

    // Vertical lines
    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    // Horizontal lines
    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Corner accent: top-left glow origin
    final glowPaint = Paint()
      ..color = AppTheme.accentCyan.withValues(alpha: 0.04)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80);
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.15),
      size.width * 0.6,
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(_GridLinePainter old) => false;
}
