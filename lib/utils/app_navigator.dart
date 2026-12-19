import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ─────────────────────────────────────────────────────────────────
// App Colors — Mint Green Cat Theme
// ─────────────────────────────────────────────────────────────────
class AppColors {
  // Mint palette (matches reference image)
  static const Color mintBg      = Color(0xFFAFDBBF);  // main background
  static const Color mintLight   = Color(0xFFC8EDD8);  // lighter surface
  static const Color mintDark    = Color(0xFF88C4A4);  // darker accent

  // Text
  static const Color textPrimary = Color(0xFF0A0A0A);  // near-black
  static const Color textSub     = Color(0xFF2A4A3A);  // dark green text
  static const Color textMuted   = Color(0xFF4A7060);  // muted green

  // Yellow/Black action
  static const Color yellow      = Color(0xFFFFD600);  // START SHOOT fill
  static const Color yellowDark  = Color(0xFFF0C800);  // pressed yellow
  static const Color black       = Color(0xFF0A0A0A);

  // Borders
  static const Color borderLight = Color(0x33000000);  // 20% black
  static const Color borderMid   = Color(0x66000000);  // 40% black
}

// ─────────────────────────────────────────────────────────────────
// Custom Page Route — fade + gentle scale-up
// ─────────────────────────────────────────────────────────────────
class CatPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  CatPageRoute({required this.page})
      : super(
          transitionDuration: const Duration(milliseconds: 420),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          pageBuilder: (_, __, ___) => page,
          transitionsBuilder: (_, animation, secondaryAnimation, child) {
            final fade = CurvedAnimation(
                parent: animation, curve: Curves.easeOut);
            final scale = Tween<double>(begin: 0.96, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOut));
            final slideOut = Tween<Offset>(
                    begin: Offset.zero, end: const Offset(-0.04, 0))
                .animate(CurvedAnimation(
                    parent: secondaryAnimation, curve: Curves.easeIn));

            return SlideTransition(
              position: slideOut,
              child: FadeTransition(
                opacity: fade,
                child: ScaleTransition(scale: scale, child: child),
              ),
            );
          },
        );
}

// ─────────────────────────────────────────────────────────────────
// Navigate with loading overlay
// ─────────────────────────────────────────────────────────────────
Future<void> catNavigateTo(BuildContext context, Widget destination) async {
  HapticFeedback.lightImpact();

  // Show the loading overlay
  showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    builder: (_) => const _CatLoadingOverlay(),
  );

  await Future.delayed(const Duration(milliseconds: 750));

  if (!context.mounted) return;
  Navigator.pop(context); // dismiss overlay

  await Navigator.push(
    context,
    CatPageRoute(page: destination),
  );
}

// ─────────────────────────────────────────────────────────────────
// Loading Overlay Widget
// ─────────────────────────────────────────────────────────────────
class _CatLoadingOverlay extends StatefulWidget {
  const _CatLoadingOverlay();

  @override
  State<_CatLoadingOverlay> createState() => _CatLoadingOverlayState();
}

class _CatLoadingOverlayState extends State<_CatLoadingOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _spinController;
  late final AnimationController _pulseController;
  late final Animation<double> _spin;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();

    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);

    _spin = Tween<double>(begin: 0.0, end: 1.0).animate(_spinController);
    _pulse = Tween<double>(begin: 0.85, end: 1.15).animate(
        CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));
    Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
            parent: AnimationController(
                vsync: this,
                duration: const Duration(milliseconds: 200))
              ..forward(),
            curve: Curves.easeIn));
  }

  @override
  void dispose() {
    _spinController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        color: AppColors.mintBg.withOpacity(0.88),
        child: Center(
          child: AnimatedBuilder(
            animation: Listenable.merge([_spin, _pulse]),
            builder: (_, __) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Spinning ring with paw center
                  Transform.scale(
                    scale: _pulse.value,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Spinning border ring
                        Transform.rotate(
                          angle: _spin.value * 6.283,
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.yellow,
                                width: 3.5,
                              ),
                            ),
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Container(
                                width: 10,
                                height: 10,
                                margin: const EdgeInsets.only(top: 2),
                                decoration: const BoxDecoration(
                                  color: AppColors.black,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Paw icon center
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: AppColors.black,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.white,
                                  size: 26,
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Tab-switch fade wrapper (for IndexedStack transitions)
// ─────────────────────────────────────────────────────────────────
class TabSwitchFade extends StatefulWidget {
  final Widget child;
  final int index;

  const TabSwitchFade({super.key, required this.child, required this.index});

  @override
  State<TabSwitchFade> createState() => _TabSwitchFadeState();
}

class _TabSwitchFadeState extends State<TabSwitchFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      value: 1.0,
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  }

  @override
  void didUpdateWidget(TabSwitchFade old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _fade, child: widget.child);
  }
}
