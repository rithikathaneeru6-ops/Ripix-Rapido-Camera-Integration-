import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'recent_captures_grid.dart';
import 'utils/app_navigator.dart';
import 'widgets/plan_bottom_sheet.dart';
import 'screens/search_screen.dart';
import 'screens/gallery_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/support_screen.dart';
import 'screens/location_confirm_screen.dart';
import 'screens/marketplace_screen.dart';
import 'services/app_session.dart';

// ─────────────────────────────────────────────────────────────────
// Theme helpers
// ─────────────────────────────────────────────────────────────────
extension _TX on BuildContext {
  bool get _dark => Theme.of(this).brightness == Brightness.dark;
  Color get tBg    => Theme.of(this).scaffoldBackgroundColor;
  Color get tFg    => Theme.of(this).colorScheme.onSurface;
  Color get tSub   => _dark ? Colors.white60  : const Color(0xFF444444);
  Color get tMuted => _dark ? Colors.white38  : const Color(0xFF888888);
  Color get tNavBg => _dark ? const Color(0xFF111111) : const Color(0xFFEEEEEE);
  Color get tDiv   => _dark
      ? Colors.white.withValues(alpha: 0.09)
      : Colors.black.withValues(alpha: 0.10);
}

// ─────────────────────────────────────────────────────────────────
// HomeScreen
// ─────────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  static const List<_NavDef> _navItems = [
    _NavDef(icon: Icons.home_outlined,          activeIcon: Icons.home_rounded,          label: 'HOME'),
    _NavDef(icon: Icons.storefront_outlined,     activeIcon: Icons.storefront_rounded,    label: 'SHOP'),
    _NavDef(icon: Icons.photo_library_outlined,  activeIcon: Icons.photo_library_rounded,  label: 'GALLERY'),
    _NavDef(icon: Icons.bar_chart_outlined,     activeIcon: Icons.bar_chart_rounded,     label: 'STATS'),
    _NavDef(icon: Icons.settings_outlined,      activeIcon: Icons.settings_rounded,      label: 'SETTINGS'),
  ];

  void _onNavTap(int i) {
    if (_currentIndex == i) return;
    HapticFeedback.selectionClick();
    setState(() => _currentIndex = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.tBg,
      body: TabSwitchFade(
        index: _currentIndex,
        child: IndexedStack(
          index: _currentIndex,
          children: const [
            _HomeTab(),
            MarketplaceScreen(),
            GalleryScreen(),
            StatsScreen(),
            SettingsScreen()
          ],
        ),
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: _currentIndex,
        navItems: _navItems,
        onTap: _onNavTap,
      ),
      // ── Support FAB — bottom right ──────────────────────────────
      floatingActionButton: _SupportFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Bottom Navigation
// ─────────────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final List<_NavDef> navItems;
  final ValueChanged<int> onTap;

  const _BottomNav({required this.currentIndex, required this.navItems, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.tNavBg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(height: 1, color: context.tDiv),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(
                navItems.length,
                (i) => _NavItem(
                  icon: navItems[i].icon,
                  activeIcon: navItems[i].activeIcon,
                  label: navItems[i].label,
                  active: currentIndex == i,
                  onTap: () => onTap(i),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon, activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({required this.icon, required this.activeIcon, required this.label,
      required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.yellow : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(active ? activeIcon : icon, size: 20,
                color: active ? AppColors.black : context.tSub),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              child: active
                  ? Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Text(label,
                          style: GoogleFonts.spaceGrotesk(
                              fontSize: 10, fontWeight: FontWeight.w800,
                              letterSpacing: 1.5, color: AppColors.black)),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Home Tab
// ─────────────────────────────────────────────────────────────────
class _HomeTab extends StatefulWidget {
  const _HomeTab();
  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  void _showPlanSheet() {
    showPlanBottomSheet(context,
        onPlanSelected: (plan) {
          // Route through Location Confirm → Search
          catNavigateTo(context, LocationConfirmScreen(selectedPlan: plan));
        });
  }

  void _showRatingDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? Colors.white : Colors.black;
    final bg = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    int currentRating = 0;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return Dialog(
            backgroundColor: bg,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('SESSION ENDED', style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 3, color: fg.withOpacity(0.5))),
                  const SizedBox(height: 16),
                  Text('Rate Aryan', style: GoogleFonts.playfairDisplay(fontSize: 28, fontWeight: FontWeight.w700, color: fg)),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      final starIndex = i + 1;
                      final active = starIndex <= currentRating;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            setDialogState(() => currentRating = starIndex);
                          },
                          child: Icon(
                            active ? Icons.star_rounded : Icons.star_outline_rounded,
                            size: 42,
                            color: active ? const Color(0xFFFFD600) : fg.withOpacity(0.1),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: fg,
                        foregroundColor: bg,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: currentRating == 0 ? null : () { 
                        HapticFeedback.selectionClick(); 
                        Navigator.pop(ctx); 
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('Thanks for your feedback!', style: GoogleFonts.spaceGrotesk(color: bg)),
                          backgroundColor: fg,
                        ));
                      },
                      child: Text('SUBMIT', style: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 2.0)),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fg    = context.tFg;
    final sub   = context.tSub;
    final muted = context.tMuted;
    final div   = context.tDiv;

    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Premium AppBar row ───────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                children: [
                  Text('RIPIX',
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 24, fontWeight: FontWeight.w700,
                          letterSpacing: 8, color: fg)),
                  const Spacer(),
                  _ThemeToggle(),
                  const SizedBox(width: 10),
                  ListenableBuilder(
                    listenable: Listenable.merge([
                      AppSession.instance.imageUrlNotifier,
                      AppSession.instance.imageBytesNotifier,
                    ]),
                    builder: (_, __) => GestureDetector(
                      onTap: () => catNavigateTo(context, const ProfileScreen()),
                      child: _AvatarCircle(
                        imageUrl:   AppSession.instance.imageUrl,
                        imageBytes: AppSession.instance.imageBytesNotifier.value,
                        size: 42,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Hero copy ────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CAPTURE\nTHE\nMOMENT.',
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 52, fontWeight: FontWeight.w800,
                          color: fg, height: 0.95, letterSpacing: -1)),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Container(
                        width: 6, height: 6,
                        decoration: BoxDecoration(
                          color: AppColors.yellow,
                          border: Border.all(color: AppColors.black, width: 1.5),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('Every frame tells a story.',
                          style: GoogleFonts.inter(
                              fontSize: 13, fontWeight: FontWeight.w400,
                              color: sub, letterSpacing: 0.2)),
                    ],
                  ),
                ],
              ),
            ),

            // ── START SHOOT OR TRACKING ────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 44, 24, 0),
              child: ListenableBuilder(
                listenable: AppSession.instance.customerBookedNotifier,
                builder: (context, _) {
                  if (AppSession.instance.customerBookedNotifier.value) {
                    return _ActiveBookingCard(
                      onEndSession: () {
                        AppSession.instance.customerBookedNotifier.value = false;
                        _showRatingDialog();
                      },
                    );
                  }

                  return Column(
                    children: [
                      _StartShootButton(onTap: _showPlanSheet),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(width: 4, height: 4,
                              decoration: BoxDecoration(color: fg, shape: BoxShape.circle)),
                          const SizedBox(width: 8),
                          Text('TAP TO BEGIN A NEW SESSION',
                              style: GoogleFonts.spaceGrotesk(
                                  fontSize: 9, fontWeight: FontWeight.w600,
                                  letterSpacing: 2.5, color: sub)),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),

            // ── Section divider ─────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 44, 24, 0),
              child: Row(
                children: [
                  Expanded(child: Container(height: 1, color: div)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        Icon(Icons.camera_alt_outlined, size: 11, color: muted),
                        const SizedBox(width: 6),
                        Text('RECENT CAPTURES',
                            style: GoogleFonts.spaceGrotesk(
                                fontSize: 9, fontWeight: FontWeight.w800,
                                letterSpacing: 3.0, color: fg)),
                      ],
                    ),
                  ),
                  Expanded(child: Container(height: 1, color: div)),
                ],
              ),
            ),

            // ── Photo grid ───────────────────────────────────────
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 20, 24, 48),
              child: RecentCapturesGrid(),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Small icon button (transparent glass pill)
// ─────────────────────────────────────────────────────────────────
class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = context.tFg;
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: fg.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: fg.withValues(alpha: 0.12), width: 1),
            ),
            child: Icon(icon, size: 20, color: fg),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Support FAB — premium floating button, bottom-right
// ─────────────────────────────────────────────────────────────────
class _SupportFab extends StatefulWidget {
  @override
  State<_SupportFab> createState() => _SupportFabState();
}

class _SupportFabState extends State<_SupportFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
    _scale = Tween<double>(begin: 1.0, end: 1.06)
        .animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _pulse.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: GestureDetector(
        onTap: () => catNavigateTo(context, const SupportScreen()),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              width: 58, height: 58,
              decoration: BoxDecoration(
                color: const Color(0xFF0A0A0A),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 20, offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  const Center(
                    child: Icon(Icons.support_agent_rounded, size: 26, color: Colors.white),
                  ),
                  // Yellow dot indicator
                  Positioned(
                    top: 10, right: 10,
                    child: Container(
                      width: 9, height: 9,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFD600),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Sun / Moon Toggle
// ─────────────────────────────────────────────────────────────────
class _ThemeToggle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = context.tFg;
    return GestureDetector(
      onTap: () { HapticFeedback.selectionClick(); AppSession.instance.toggleTheme(); },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: fg.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: fg.withValues(alpha: 0.12), width: 1),
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                child: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  key: ValueKey(isDark), size: 19, color: fg,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Avatar Circle — web-safe (memory > network > icon)
// ─────────────────────────────────────────────────────────────────
class _AvatarCircle extends StatelessWidget {
  final String imageUrl;
  final Uint8List? imageBytes;
  final double size;

  const _AvatarCircle({required this.imageUrl, this.imageBytes, this.size = 42});

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (imageBytes != null) {
      child = Image.memory(imageBytes!, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback());
    } else if (imageUrl.trim().isNotEmpty) {
      child = Image.network(imageUrl, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback());
    } else {
      child = _fallback();
    }

    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: AppColors.black, shape: BoxShape.circle,
        boxShadow: [BoxShadow(
          color: AppColors.black.withValues(alpha: 0.22),
          blurRadius: 10, offset: const Offset(0, 2),
        )],
      ),
      child: ClipOval(child: child),
    );
  }

  Widget _fallback() => const Icon(Icons.person_outline, size: 20, color: Colors.white);
}

// ─────────────────────────────────────────────────────────────────
// START SHOOT Button
// ─────────────────────────────────────────────────────────────────
class _StartShootButton extends StatefulWidget {
  final VoidCallback onTap;
  const _StartShootButton({required this.onTap});
  @override
  State<_StartShootButton> createState() => __StartShootButtonState();
}

class __StartShootButtonState extends State<_StartShootButton> {
  bool _isDown = false, _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final inv = _isDown || _isHovered;
    return Transform.scale(
      scale: _isDown ? 0.96 : (_isHovered ? 1.02 : 1.0),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit:  (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTapDown:   (_) { setState(() => _isDown = true); HapticFeedback.lightImpact(); },
          onTapUp:     (_) { setState(() => _isDown = false); widget.onTap(); },
          onTapCancel: ()  => setState(() => _isDown = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: double.infinity, height: 76,
            decoration: BoxDecoration(
              color: inv ? AppColors.black : AppColors.yellow,
              border: Border.all(color: AppColors.black, width: 2.5),
              boxShadow: inv ? [] : [
                BoxShadow(color: AppColors.yellow.withValues(alpha: 0.45),
                    blurRadius: 24, offset: const Offset(0, 8)),
              ],
            ),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.camera_alt_outlined,
                        key: ValueKey(inv), size: 22,
                        color: inv ? AppColors.yellow : AppColors.black),
                  ),
                  const SizedBox(width: 12),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 180),
                    style: GoogleFonts.spaceGrotesk(
                        fontSize: 17, fontWeight: FontWeight.w900,
                        letterSpacing: 5.0,
                        color: inv ? AppColors.yellow : AppColors.black),
                    child: const Text('START SHOOT'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Nav definition
// ─────────────────────────────────────────────────────────────────
class _NavDef {
  final IconData icon, activeIcon;
  final String label;
  const _NavDef({required this.icon, required this.activeIcon, required this.label});
}

// ─────────────────────────────────────────────────────────────────
// Active Booking Card (Tracking Mock)
// ─────────────────────────────────────────────────────────────────
class _ActiveBookingCard extends StatelessWidget {
  final VoidCallback onEndSession;
  const _ActiveBookingCard({required this.onEndSession});

  @override
  Widget build(BuildContext context) {
    final fg = context.tFg;
    final bg = context.tBg;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: fg.withOpacity(0.04),
        border: Border.all(color: fg.withOpacity(0.12), width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 10, height: 10,
                decoration: const BoxDecoration(color: Color(0xFF22C55E), shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Text('PHOTOGRAPHER EN ROUTE', style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 2, color: fg.withOpacity(0.5))),
            ],
          ),
          const SizedBox(height: 16),
          Text('Aryan is 5 mins away', style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.w800, color: fg)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: onEndSession,
              child: Text('END MOCK SESSION', style: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
            ),
          ),
        ],
      ),
    );
  }
}

