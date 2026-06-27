import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

// ─── Tier Model ────────────────────────────────────────────────────────────

class _PricingTier {
  final String id;
  final String name;
  final String price;
  final String period;
  final String annualPrice;
  final String tagline;
  final String ctaLabel;
  final Color accentColor;
  final Color ctaBgColor;
  final Color ctaTextColor;
  final bool isRecommended;
  final String badge;
  final List<_PricingFeature> features;

  const _PricingTier({
    required this.id,
    required this.name,
    required this.price,
    required this.period,
    required this.annualPrice,
    required this.tagline,
    required this.ctaLabel,
    required this.accentColor,
    required this.ctaBgColor,
    required this.ctaTextColor,
    required this.isRecommended,
    required this.badge,
    required this.features,
  });
}

class _PricingFeature {
  final String text;
  final bool included;
  final bool highlighted;

  const _PricingFeature(this.text,
      {this.included = true, this.highlighted = false});
}

// ─── Static Tier Data ──────────────────────────────────────────────────────

const _tiers = [
  _PricingTier(
    id: 'free',
    name: 'FREE',
    price: '\$0',
    period: 'forever',
    annualPrice: '\$0',
    tagline: 'Launch your career as a Fleet Commander',
    ctaLabel: 'START FOR FREE',
    accentColor: AppTheme.textSecondary,
    ctaBgColor: AppTheme.bgSurface,
    ctaTextColor: AppTheme.textPrimary,
    isRecommended: false,
    badge: '',
    features: [
      _PricingFeature('3 fleet dispatches per day'),
      _PricingFeature('1 ship blueprint slot'),
      _PricingFeature('Galaxy sectors — Tier 1 & 2 only'),
      _PricingFeature('Co-Op Alliance Hub access'),
      _PricingFeature('Basic battle log viewer'),
      _PricingFeature('Community chat'),
      _PricingFeature('Advanced analytics',
          included: false),
      _PricingFeature('Tier 3–5 sectors', included: false),
      _PricingFeature('Custom fleet name', included: false),
    ],
  ),
  _PricingTier(
    id: 'pro',
    name: 'PRO',
    price: '\$9',
    period: '/month',
    annualPrice: '\$86',
    tagline: 'For serious commanders ready to dominate',
    ctaLabel: 'GO PRO',
    accentColor: AppTheme.accentCyan,
    ctaBgColor: AppTheme.accentCyan,
    ctaTextColor: AppTheme.bgDeep,
    isRecommended: true,
    badge: 'MOST POPULAR',
    features: [
      _PricingFeature('Unlimited fleet dispatches',
          highlighted: true),
      _PricingFeature('10 ship blueprint slots',
          highlighted: true),
      _PricingFeature('All galaxy sectors — Tier 1–4',
          highlighted: true),
      _PricingFeature('Priority Co-Op Alliance slots'),
      _PricingFeature('Full battle log with analytics'),
      _PricingFeature('Custom fleet name & callsign'),
      _PricingFeature('Commander profile badge'),
      _PricingFeature('Everything in Free'),
      _PricingFeature('Omega Nexus (Tier 5)',
          included: false),
    ],
  ),
  _PricingTier(
    id: 'premium',
    name: 'PREMIUM',
    price: '\$19',
    period: '/month',
    annualPrice: '\$182',
    tagline: 'Absolute dominion over the galaxy',
    ctaLabel: 'COMMAND ALL',
    accentColor: AppTheme.accentAmber,
    ctaBgColor: AppTheme.accentAmber,
    ctaTextColor: AppTheme.bgDeep,
    isRecommended: false,
    badge: 'COMMANDER EDITION',
    features: [
      _PricingFeature('Everything in Pro',
          highlighted: true),
      _PricingFeature('Unlimited blueprint slots',
          highlighted: true),
      _PricingFeature('Omega Nexus — Tier 5 access',
          highlighted: true),
      _PricingFeature('Dedicated alliance server'),
      _PricingFeature('Early access to new sectors'),
      _PricingFeature('Exclusive Dreadnought skins'),
      _PricingFeature('Commander battle-log export'),
      _PricingFeature('Priority support channel'),
      _PricingFeature('Sovereign rank & profile frame'),
    ],
  ),
];

// ─── Screen ────────────────────────────────────────────────────────────────

class PricingScreen extends StatefulWidget {
  const PricingScreen({super.key});

  @override
  State<PricingScreen> createState() => _PricingScreenState();
}

class _PricingScreenState extends State<PricingScreen>
    with SingleTickerProviderStateMixin {
  bool _annual = false;

  late final AnimationController _headerCtrl;
  late final Animation<double> _headerFade;

  @override
  void initState() {
    super.initState();
    _headerCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _headerFade = CurvedAnimation(
      parent: _headerCtrl,
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _headerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDeep,
      appBar: AppBar(
        title: const Text('PRICING'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: AppTheme.textSecondary),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/'),
        ),
      ),
      body: FadeTransition(
        opacity: _headerFade,
        child: CustomScrollView(
          slivers: [
            // ── Page Header ──────────────────────────────────────────────
            SliverToBoxAdapter(
              child: _PricingHeader(
                annual: _annual,
                onToggle: (v) => setState(() => _annual = v),
              ),
            ),

            // ── Tier Cards ───────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: SliverList.separated(
                itemCount: _tiers.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (_, i) => _TierCard(
                  tier: _tiers[i],
                  annual: _annual,
                ),
              ),
            ),

            // ── Comparison footnote ──────────────────────────────────────
            const SliverToBoxAdapter(child: _ComparisonFootnote()),

            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }
}

// ─── Pricing Header ────────────────────────────────────────────────────────

class _PricingHeader extends StatelessWidget {
  final bool annual;
  final ValueChanged<bool> onToggle;

  const _PricingHeader({required this.annual, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        children: [
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (b) => const LinearGradient(
              colors: [AppTheme.accentCyan, AppTheme.accentBlue],
            ).createShader(b),
            child: Text(
              'CHOOSE YOUR RANK',
              textAlign: TextAlign.center,
              style: GoogleFonts.orbitron(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 2.5,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Scale your command from a lone scout to a sovereign fleet admiral.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 22),

          // ── Billing toggle ────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.bgCardBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ToggleOption(
                  label: 'MONTHLY',
                  active: !annual,
                  onTap: () => onToggle(false),
                ),
                _ToggleOption(
                  label: 'ANNUAL',
                  sublabel: 'SAVE 20%',
                  active: annual,
                  onTap: () => onToggle(true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleOption extends StatelessWidget {
  final String label;
  final String? sublabel;
  final bool active;
  final VoidCallback onTap;

  const _ToggleOption({
    required this.label,
    this.sublabel,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppTheme.accentCyan : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.exo(
                color: active ? AppTheme.bgDeep : AppTheme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            if (sublabel != null)
              Text(
                sublabel!,
                style: GoogleFonts.exo(
                  color: active
                      ? AppTheme.bgDeep.withValues(alpha: 0.7)
                      : AppTheme.accentGreen,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Tier Card ─────────────────────────────────────────────────────────────

class _TierCard extends StatelessWidget {
  final _PricingTier tier;
  final bool annual;

  const _TierCard({required this.tier, required this.annual});

  @override
  Widget build(BuildContext context) {
    final border = tier.isRecommended
        ? AppTheme.glowBorderDecoration(tier.accentColor)
        : tier.id == 'premium'
            ? AppTheme.glowBorderDecoration(tier.accentColor)
            : AppTheme.cardDecoration;

    return Container(
      decoration: border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Card header ────────────────────────────────────────────────
          _TierCardHeader(tier: tier, annual: annual),

          // ── Divider ────────────────────────────────────────────────────
          Container(height: 1, color: AppTheme.bgCardBorder),

          // ── Feature list ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              children: tier.features
                  .map((f) => _FeatureRow(
                        feature: f,
                        accentColor: tier.accentColor,
                      ))
                  .toList(),
            ),
          ),

          // ── CTA button ─────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: _TierCTAButton(tier: tier),
          ),
        ],
      ),
    );
  }
}

// ─── Tier Card Header ──────────────────────────────────────────────────────

class _TierCardHeader extends StatelessWidget {
  final _PricingTier tier;
  final bool annual;

  const _TierCardHeader({required this.tier, required this.annual});

  @override
  Widget build(BuildContext context) {
    final displayPrice =
        annual ? tier.annualPrice : tier.price;
    final displayPeriod =
        annual && tier.id != 'free' ? '/year' : tier.period;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name + badge row
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                tier.name,
                style: GoogleFonts.orbitron(
                  color: tier.accentColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const Spacer(),
              if (tier.badge.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: tier.accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: tier.accentColor.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    tier.badge,
                    style: GoogleFonts.orbitron(
                      color: tier.accentColor,
                      fontSize: 7,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 10),

          // Price display
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                displayPrice,
                style: GoogleFonts.orbitron(
                  color: AppTheme.textPrimary,
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  displayPeriod,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Annual saving callout
          if (annual && tier.id != 'free')
            Row(
              children: [
                const Icon(Icons.savings_rounded,
                    color: AppTheme.accentGreen, size: 12),
                const SizedBox(width: 5),
                Text(
                  'Billed annually — 2 months free',
                  style: const TextStyle(
                    color: AppTheme.accentGreen,
                    fontSize: 11,
                  ),
                ),
              ],
            ),

          const SizedBox(height: 8),

          // Tagline
          Text(
            tier.tagline,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Feature Row ───────────────────────────────────────────────────────────

class _FeatureRow extends StatelessWidget {
  final _PricingFeature feature;
  final Color accentColor;

  const _FeatureRow({required this.feature, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    final color = feature.included
        ? (feature.highlighted ? accentColor : AppTheme.textPrimary)
        : AppTheme.textMuted;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 2),
            child: Icon(
              feature.included
                  ? Icons.check_circle_rounded
                  : Icons.cancel_outlined,
              color: feature.included
                  ? (feature.highlighted
                      ? accentColor
                      : AppTheme.accentGreen.withValues(alpha: 0.7))
                  : AppTheme.textMuted.withValues(alpha: 0.5),
              size: 15,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              feature.text,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: feature.highlighted
                    ? FontWeight.w600
                    : FontWeight.normal,
                height: 1.3,
                decoration: feature.included
                    ? null
                    : TextDecoration.lineThrough,
                decorationColor: AppTheme.textMuted.withValues(alpha: 0.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── CTA Button ────────────────────────────────────────────────────────────

class _TierCTAButton extends StatelessWidget {
  final _PricingTier tier;
  const _TierCTAButton({required this.tier});

  @override
  Widget build(BuildContext context) {
    if (tier.id == 'free') {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: () => context.go('/dashboard'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppTheme.textPrimary,
            side:
                BorderSide(color: AppTheme.textSecondary.withValues(alpha: 0.5)),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            tier.ctaLabel,
            style: GoogleFonts.exo(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: GestureDetector(
        onTap: () => _handlePaidTier(context),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: tier.ctaBgColor,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: tier.accentColor.withValues(alpha: 0.30),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                tier.id == 'premium'
                    ? Icons.military_tech_rounded
                    : Icons.trending_up_rounded,
                color: tier.ctaTextColor,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                tier.ctaLabel,
                style: GoogleFonts.orbitron(
                  color: tier.ctaTextColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handlePaidTier(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.construction_rounded,
              color: tier.accentColor,
              size: 16,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${tier.name} billing coming soon — stay tuned, Commander.',
                style: TextStyle(color: tier.accentColor),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.bgCard,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

// ─── Comparison Footnote ───────────────────────────────────────────────────

class _ComparisonFootnote extends StatelessWidget {
  const _ComparisonFootnote();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        children: [
          Container(height: 1, color: AppTheme.bgCardBorder),
          const SizedBox(height: 20),
          const Icon(Icons.lock_open_rounded,
              color: AppTheme.textMuted, size: 20),
          const SizedBox(height: 10),
          const Text(
            'All plans include end-to-end encrypted fleet data.\n'
            'No credit card required for Free tier.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.textMuted,
              fontSize: 12,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 24,
            children: const [
              _FootnoteItem(
                  icon: Icons.swap_horiz_rounded, label: 'Cancel anytime'),
              _FootnoteItem(
                  icon: Icons.verified_rounded, label: 'No hidden fees'),
              _FootnoteItem(
                  icon: Icons.support_agent_rounded,
                  label: '24/7 battle support'),
            ],
          ),
        ],
      ),
    );
  }
}

class _FootnoteItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FootnoteItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppTheme.textMuted, size: 13),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textMuted,
            fontSize: 11,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}
