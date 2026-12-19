import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/shoot_plan.dart';
import '../utils/app_navigator.dart';
import '../services/app_session.dart';

// ─────────────────────────────────────────────────────────────────
// State enum — drives entire screen
// ─────────────────────────────────────────────────────────────────
enum _MatchingStatus { searching, found, confirmed, rejected }

/// Full-screen Uber-style photographer search & match screen.
class SearchScreen extends StatefulWidget {
  final ShootPlan selectedPlan;
  const SearchScreen({super.key, required this.selectedPlan});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with TickerProviderStateMixin {
  _MatchingStatus _status = _MatchingStatus.searching;
  bool _portfolioVisible = false;

  // ── 3 staggered pulse rings ─────────────────────────────────────
  late final List<AnimationController> _pulseControllers;
  late final List<Animation<double>> _pulseScales;
  late final List<Animation<double>> _pulseOpacities;

  // ── Card slide-in ───────────────────────────────────────────────
  late final AnimationController _cardController;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _cardFade;

  // ── Portfolio reveal ────────────────────────────────────────────
  late final AnimationController _portfolioController;
  late final Animation<double> _portfolioHeight;

  Timer? _matchTimer;

  @override
  void initState() {
    super.initState();

    // Pulse rings
    _pulseControllers = List.generate(3, (_) {
      return AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2000),
      );
    });
    _pulseScales = _pulseControllers
        .map((c) => Tween<double>(begin: 0.0, end: 1.0)
            .animate(CurvedAnimation(parent: c, curve: Curves.easeOut)))
        .toList();
    _pulseOpacities = _pulseControllers
        .map((c) => Tween<double>(begin: 0.55, end: 0.0)
            .animate(CurvedAnimation(parent: c, curve: Curves.easeOut)))
        .toList();

    for (int i = 0; i < _pulseControllers.length; i++) {
      Future.delayed(Duration(milliseconds: i * 650), () {
        if (mounted) _pulseControllers[i].repeat();
      });
    }

    // Card entrance
    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _cardSlide = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _cardController, curve: Curves.easeOut));
    _cardFade =
        CurvedAnimation(parent: _cardController, curve: Curves.easeIn);

    // Portfolio accordion
    _portfolioController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _portfolioHeight = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _portfolioController, curve: Curves.easeOut));

    // Simulate match after 3s
    _matchTimer = Timer(const Duration(seconds: 3), _onPhotographerFound);
  }

  void _onPhotographerFound() {
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    setState(() => _status = _MatchingStatus.found);
    _cardController.forward();
  }

  void _togglePortfolio() {
    setState(() => _portfolioVisible = !_portfolioVisible);
    if (_portfolioVisible) {
      _portfolioController.forward();
    } else {
      _portfolioController.reverse();
    }
  }

  void _onAccept() {
    HapticFeedback.heavyImpact();
    setState(() => _status = _MatchingStatus.confirmed);
  }

  void _onReject() {
    HapticFeedback.lightImpact();
    setState(() {
      _status = _MatchingStatus.rejected;
      _portfolioVisible = false;
    });
    _portfolioController.reverse();
    _cardController.reset();
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) {
        setState(() => _status = _MatchingStatus.searching);
        _matchTimer = Timer(const Duration(seconds: 3), _onPhotographerFound);
      }
    });
  }

  @override
  void dispose() {
    for (final c in _pulseControllers) c.dispose();
    _cardController.dispose();
    _portfolioController.dispose();
    _matchTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg   = Theme.of(context).scaffoldBackgroundColor;
    final fg   = Theme.of(context).colorScheme.onSurface;
    final sub  = isDark ? Colors.white54 : Colors.black45;
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Icon(Icons.arrow_back_ios_new_rounded, color: fg, size: 18),
        ),
        title: Text('RIPIX',
            style: GoogleFonts.playfairDisplay(
                fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: 6, color: fg)),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: fg.withValues(alpha: 0.10)),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Plan badge
            _PlanBadge(plan: widget.selectedPlan),

            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: _status == _MatchingStatus.confirmed
                    ? _ConfirmedView(key: const ValueKey('confirmed'), fg: fg, sub: sub)
                    : Stack(
                        key: const ValueKey('search'),
                        alignment: Alignment.center,
                        children: [
                          // Pulse rings
                          _PulseRings(
                            scales: _pulseScales,
                            opacities: _pulseOpacities,
                          ),

                          // Center: cat paw / check
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _CenterDot(found: _status == _MatchingStatus.found),
                              const SizedBox(height: 28),
                              _SearchLabel(status: _status),
                            ],
                          ),

                          // Photographer card slides up
                          if (_status == _MatchingStatus.found ||
                              _status == _MatchingStatus.rejected)
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: SlideTransition(
                                position: _cardSlide,
                                child: FadeTransition(
                                  opacity: _cardFade,
                                  child: _PhotographerCard(
                                    status: _status,
                                    portfolioAnimation: _portfolioHeight,
                                    portfolioVisible: _portfolioVisible,
                                    onTogglePortfolio: _togglePortfolio,
                                    onAccept: _onAccept,
                                    onReject: _onReject,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Plan Badge
// ─────────────────────────────────────────────────────────────────
class _PlanBadge extends StatelessWidget {
  final ShootPlan plan;
  const _PlanBadge({required this.plan});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.black,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(plan.icon, color: Colors.white, size: 14),
          const SizedBox(width: 10),
          Text(
            '${plan.name}  ·  ${plan.duration}  ·  ${plan.price}',
            style: GoogleFonts.spaceGrotesk(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Uber-style Pulse Rings
// ─────────────────────────────────────────────────────────────────
class _PulseRings extends StatelessWidget {
  final List<Animation<double>> scales;
  final List<Animation<double>> opacities;
  const _PulseRings({required this.scales, required this.opacities});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: List.generate(scales.length, (i) {
          return AnimatedBuilder(
            animation: scales[i],
            builder: (_, __) => Transform.scale(
              scale: scales[i].value,
              child: Opacity(
                opacity: opacities[i].value.clamp(0.0, 1.0),
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black, width: 1.5),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Center Dot — cat paw while searching, check when found
// ─────────────────────────────────────────────────────────────────
class _CenterDot extends StatelessWidget {
  final bool found;
  const _CenterDot({required this.found});

  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onSurface;
    final bg = Theme.of(context).scaffoldBackgroundColor;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      width: found ? 72 : 60,
      height: found ? 72 : 60,
      decoration: BoxDecoration(
        color: found ? fg : bg,
        shape: BoxShape.circle,
        border: Border.all(color: fg, width: 2.5),
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: found
              ? Icon(Icons.check_rounded,
                  key: const ValueKey('check'), color: bg, size: 30)
              : Icon(Icons.camera_alt_outlined,
                  key: const ValueKey('cam'), color: fg, size: 24),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Search Label — cat-themed copy
// ─────────────────────────────────────────────────────────────────
class _SearchLabel extends StatelessWidget {
  final _MatchingStatus status;
  const _SearchLabel({required this.status});

  @override
  Widget build(BuildContext context) {
    final String heading;
    final String sub;

    switch (status) {
      case _MatchingStatus.searching:
        heading = 'Searching...';
        sub = 'Finding your Ripix Photographer\nnearby';
        break;
      case _MatchingStatus.found:
        heading = 'Photographer Found!';
        sub = 'Review the profile below';
        break;
      case _MatchingStatus.rejected:
        heading = 'Searching again...';
        sub = 'Finding another photographer\nnearby for you';
        break;
      default:
        heading = '';
        sub = '';
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Column(
        key: ValueKey(status),
        children: [
          Text(
            heading,
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            sub,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: Theme.of(context).brightness == Brightness.dark ? Colors.white54 : Colors.black45,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Photographer Found Card
// ─────────────────────────────────────────────────────────────────
class _PhotographerCard extends StatelessWidget {
  final _MatchingStatus status;
  final Animation<double> portfolioAnimation;
  final bool portfolioVisible;
  final VoidCallback onTogglePortfolio;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  static const List<_PortfolioItem> _portfolio = [
    _PortfolioItem(label: 'Street', tone: Color(0xFFE0E0E0)),
    _PortfolioItem(label: 'Portrait', tone: Color(0xFFD4D4D4)),
    _PortfolioItem(label: 'Fashion', tone: Color(0xFFCACACA)),
    _PortfolioItem(label: 'Golden Hr', tone: Color(0xFFBFBFBF)),
    _PortfolioItem(label: 'Night', tone: Color(0xFFB5B5B5)),
  ];

  const _PhotographerCard({
    required this.status,
    required this.portfolioAnimation,
    required this.portfolioVisible,
    required this.onTogglePortfolio,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final bool active = status == _MatchingStatus.found;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = Theme.of(context).scaffoldBackgroundColor;
    final fg  = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? Colors.white54 : Colors.black54;

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        border: Border(top: BorderSide(color: fg.withValues(alpha: 0.15), width: 2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Photographer Header ───────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            child: Row(
              children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
                  child: Center(child: Icon(Icons.person_outline, size: 28, color: cardBg)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Aryan (Pro Photographer)',
                          style: GoogleFonts.playfairDisplay(
                              fontSize: 15, fontWeight: FontWeight.w700, color: fg)),
                      const SizedBox(height: 4),
                      Row(children: [
                        Icon(Icons.star_rounded, size: 12, color: const Color(0xFFFFD600)),
                        const SizedBox(width: 4),
                        Text('4.9 · 127 shoots · 0.8 km',
                            style: GoogleFonts.inter(
                                fontSize: 11, color: sub, fontWeight: FontWeight.w500)),
                      ]),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  color: const Color(0xFF22C55E),
                  child: Text('LIVE',
                      style: GoogleFonts.spaceGrotesk(
                          fontSize: 9, fontWeight: FontWeight.w800,
                          letterSpacing: 2, color: Colors.white)),
                ),
              ],
            ),
          ),

          // ── View Portfolio button ─────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: GestureDetector(
              onTap: active ? onTogglePortfolio : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity, height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: portfolioVisible ? fg : cardBg,
                  border: Border.all(
                      color: portfolioVisible ? fg : fg.withValues(alpha: 0.15), width: 1.5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      portfolioVisible ? Icons.expand_less_rounded : Icons.photo_library_outlined,
                      size: 16, color: portfolioVisible ? cardBg : fg),
                    const SizedBox(width: 8),
                    Text(portfolioVisible ? 'HIDE PORTFOLIO' : 'VIEW PORTFOLIO',
                        style: GoogleFonts.spaceGrotesk(
                            fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 2.5,
                            color: portfolioVisible ? cardBg : fg)),
                  ],
                ),
              ),
            ),
          ),

          // ── Portfolio Accordion ───────────────────────────────
          SizeTransition(
            sizeFactor: portfolioAnimation,
            axisAlignment: -1,
            child: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: _portfolio.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (_, i) => _PortfolioThumb(item: _portfolio[i]),
                ),
              ),
            ),
          ),

          // ── Action Buttons ────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: active ? onReject : null,
                    child: Container(
                      height: 52, alignment: Alignment.center,
                      decoration: BoxDecoration(
                          border: Border.all(color: fg.withValues(alpha: 0.15), width: 1.5)),
                      child: Text('PASS',
                          style: GoogleFonts.spaceGrotesk(
                              fontSize: 12, fontWeight: FontWeight.w800,
                              letterSpacing: 3.0, color: fg)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: active ? onAccept : null,
                    child: Container(
                      height: 52, alignment: Alignment.center,
                      color: fg,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_outline, size: 14, color: cardBg),
                          const SizedBox(width: 8),
                          Text('ACCEPT MATCH',
                              style: GoogleFonts.spaceGrotesk(
                                  fontSize: 12, fontWeight: FontWeight.w800,
                                  letterSpacing: 2.0, color: cardBg)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Portfolio thumbnail with shimmer
// ─────────────────────────────────────────────────────────────────
class _PortfolioThumb extends StatefulWidget {
  final _PortfolioItem item;
  const _PortfolioThumb({required this.item});

  @override
  State<_PortfolioThumb> createState() => _PortfolioThumbState();
}

class _PortfolioThumbState extends State<_PortfolioThumb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmer;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmer,
      builder: (_, __) => Container(
        width: 72,
        height: 100,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              widget.item.tone,
              Color.lerp(widget.item.tone, const Color(0xFFC0C0C0),
                  _shimmer.value)!,
              widget.item.tone,
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            color: Colors.black.withOpacity(0.35),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
            child: Text(
              widget.item.label.toUpperCase(),
              textAlign: TextAlign.center,
              style: GoogleFonts.spaceGrotesk(
                fontSize: 7,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Confirmed View
// ─────────────────────────────────────────────────────────────────
class _ConfirmedView extends StatelessWidget {
  final Color fg;
  final Color sub;
  const _ConfirmedView({super.key, required this.fg, required this.sub});

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88, height: 88,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
              child: Center(child: Icon(Icons.check_rounded, color: bg, size: 44)),
            ),
            const SizedBox(height: 32),
            Text('SESSION\nCONFIRMED!',
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                    fontSize: 36, fontWeight: FontWeight.w800,
                    letterSpacing: -0.5, color: fg, height: 1.05)),
            const SizedBox(height: 16),
            Text('Aryan is on his way.\nExpected arrival: 8 mins.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 14, color: sub, height: 1.6)),
            const SizedBox(height: 40),
            GestureDetector(
              onTap: () {
                AppSession.instance.customerBookedNotifier.value = true;
                Navigator.popUntil(context, (r) => r.isFirst);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                decoration: BoxDecoration(border: Border.all(color: fg, width: 1.5)),
                child: Text('BACK TO HOME',
                    style: GoogleFonts.spaceGrotesk(
                        fontSize: 12, fontWeight: FontWeight.w800,
                        letterSpacing: 3.0, color: fg)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PortfolioItem {
  final String label;
  final Color tone;
  const _PortfolioItem({required this.label, required this.tone});
}
