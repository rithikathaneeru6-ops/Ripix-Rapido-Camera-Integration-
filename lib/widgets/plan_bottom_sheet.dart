import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/shoot_plan.dart';

/// Shows the three shoot plan tiers as a draggable bottom sheet.
void showPlanBottomSheet(
  BuildContext context, {
  required ValueChanged<ShootPlan> onPlanSelected,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  showModalBottomSheet(
    context: context,
    backgroundColor: isDark ? const Color(0xFF141414) : Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
    builder: (_) => _PlanSheet(onPlanSelected: onPlanSelected),
  );
}

class _PlanSheet extends StatefulWidget {
  final ValueChanged<ShootPlan> onPlanSelected;
  const _PlanSheet({required this.onPlanSelected});

  @override
  State<_PlanSheet> createState() => _PlanSheetState();
}

class _PlanSheetState extends State<_PlanSheet> {
  String? _pressedId;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF141414) : Colors.white;
    final fg = Theme.of(context).colorScheme.onSurface;
    final sub = isDark ? Colors.white54 : Colors.black54;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag Handle
            Center(
              child: Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 28),
                decoration: BoxDecoration(
                  color: fg.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: [
                Icon(Icons.calendar_today_outlined, size: 14, color: sub),
                const SizedBox(width: 8),
                Text('CHOOSE YOUR SESSION',
                    style: GoogleFonts.spaceGrotesk(
                        fontSize: 10, fontWeight: FontWeight.w700,
                        letterSpacing: 3.0, color: sub)),
              ],
            ),
            const SizedBox(height: 8),
            Text('How long do\nyou need?',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 30, fontWeight: FontWeight.w700,
                    color: fg, height: 1.1)),
            const SizedBox(height: 28),
            ...ShootPlan.all.map(
              (plan) => _PlanTile(
                plan: plan,
                isPressed: _pressedId == plan.id,
                fg: fg,
                bg: bg,
                onTap: () {
                  setState(() => _pressedId = plan.id);
                  Future.delayed(const Duration(milliseconds: 180), () {
                    if (!mounted) return;
                    Navigator.of(context).pop();
                    widget.onPlanSelected(plan);
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Individual Plan Tile
// ─────────────────────────────────────────────────────────────────
class _PlanTile extends StatefulWidget {
  final ShootPlan plan;
  final bool isPressed;
  final Color fg, bg;
  final VoidCallback onTap;

  const _PlanTile({
    required this.plan,
    required this.isPressed,
    required this.fg,
    required this.bg,
    required this.onTap,
  });

  @override
  State<_PlanTile> createState() => _PlanTileState();
}

class _PlanTileState extends State<_PlanTile> {
  bool _isDown = false;

  @override
  Widget build(BuildContext context) {
    final bool active = _isDown || widget.isPressed;
    final fg = widget.fg;

    // Use yellow + black for active state for unmissable high-contrast
    final activeBg = const Color(0xFFFFD600);
    final activeFg = const Color(0xFF0A0A0A);
    
    final inactiveBg = fg.withValues(alpha: 0.05);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isDown = true),
        onTapUp: (_) {
          setState(() => _isDown = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _isDown = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            color: active ? activeBg : inactiveBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? activeBg : fg.withValues(alpha: 0.20),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              // Icon badge
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: active ? activeFg : fg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.plan.icon,
                  color: active ? activeBg : Theme.of(context).scaffoldBackgroundColor,
                ),
              ),
              const SizedBox(width: 16),

              // Name + tagline
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          widget.plan.name,
                          style: GoogleFonts.spaceGrotesk(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                            color: active ? activeFg : fg,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: active
                                  ? activeFg.withValues(alpha: 0.35)
                                  : fg.withValues(alpha: 0.25),
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            widget.plan.duration,
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: active
                                  ? activeFg.withValues(alpha: 0.8)
                                  : fg.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.plan.tagline,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: active
                            ? activeFg.withValues(alpha: 0.7)
                            : fg.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),

              // Price
              Text(
                widget.plan.price,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: active ? activeFg : fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
