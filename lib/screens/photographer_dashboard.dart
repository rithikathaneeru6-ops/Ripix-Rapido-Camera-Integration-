import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import '../utils/app_navigator.dart';
import '../login_screen.dart';
import 'profile_screen.dart';
import 'workshop_screen.dart';
import '../services/app_session.dart';

class PhotographerDashboard extends StatefulWidget {
  const PhotographerDashboard({super.key});

  @override
  State<PhotographerDashboard> createState() => _PhotographerDashboardState();
}

class _PhotographerDashboardState extends State<PhotographerDashboard> {
  bool _isOnline = false;
  
  void _toggleOnline(bool v) {
    setState(() => _isOnline = v);
    if (v) {
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted || !_isOnline) return;
        _showLiveRequestPopup();
      });
    }
  }

  void _showLiveRequestPopup() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final fg = isDark ? Colors.white : Colors.black;

    showModalBottomSheet(
      context: context,
      backgroundColor: bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 12, height: 12,
                    decoration: const BoxDecoration(color: Color(0xFF22C55E), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Text('NEW REQUEST', style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 2, color: fg)),
                ],
              ),
              const SizedBox(height: 16),
              Text('2km away | Quick Session', style: GoogleFonts.playfairDisplay(fontSize: 24, fontWeight: FontWeight.w700, color: fg)),
              const SizedBox(height: 8),
              Text('Client: Rithi • 15 mins shoot • ₹299', style: GoogleFonts.inter(fontSize: 14, color: fg.withOpacity(0.6))),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), side: BorderSide(color: fg.withOpacity(0.2))),
                      onPressed: () => Navigator.pop(context),
                      child: Text('DECLINE', style: GoogleFonts.spaceGrotesk(color: fg, letterSpacing: 1.5, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFD600), padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
                      onPressed: () => Navigator.pop(context),
                      child: Text('ACCEPT', style: GoogleFonts.spaceGrotesk(color: Colors.black, letterSpacing: 1.5, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  void _onSignOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      CatPageRoute(page: const LoginScreen()),
      (_) => false,
    );
  }

  void _navigateToWorkshop() {
    Navigator.of(context).push(CatPageRoute(page: const WorkshopScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final fg = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        centerTitle: true,
        title: const _ThemeToggle(),
        actions: [
          // Profile icon
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(CatPageRoute(page: const ProfileScreen()));
            },
            child: Container(
              margin: const EdgeInsets.only(right: 20),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: fg,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(Icons.person_outline, size: 18, color: bg),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Text('Welcome back,',
                style: GoogleFonts.inter(
                    fontSize: 14, color: fg.withOpacity(0.6))),
            const SizedBox(height: 4),
            Text('Photographer',
                style: GoogleFonts.playfairDisplay(
                    fontSize: 28, fontWeight: FontWeight.w700, color: fg)),
            
            const SizedBox(height: 40),

            // Go Online Switch
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _isOnline ? const Color(0xFF22C55E).withOpacity(0.1) : fg.withOpacity(0.05),
                border: Border.all(
                  color: _isOnline ? const Color(0xFF22C55E) : fg.withOpacity(0.1),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(
                    _isOnline ? Icons.sensors_rounded : Icons.sensors_off_rounded,
                    color: _isOnline ? const Color(0xFF22C55E) : fg,
                    size: 28,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_isOnline ? 'You are ONLINE' : 'You are OFFLINE',
                            style: GoogleFonts.spaceGrotesk(
                                fontSize: 14, fontWeight: FontWeight.w800, color: fg)),
                        Text(_isOnline ? 'Waiting for shoot requests...' : 'Go online to receive matches',
                            style: GoogleFonts.inter(fontSize: 12, color: fg.withOpacity(0.6))),
                      ],
                    ),
                  ),
                  Switch(
                    value: _isOnline,
                    activeColor: const Color(0xFF22C55E),
                    onChanged: _toggleOnline,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Total Earnings Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: fg.withOpacity(0.1), width: 1.5),
              ),
              child: Column(
                children: [
                  Text('TOTAL EARNINGS',
                      style: GoogleFonts.spaceGrotesk(
                          fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 2.0, color: fg.withOpacity(0.5))),
                  const SizedBox(height: 12),
                  Text('₹42,500',
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 48, fontWeight: FontWeight.w900, color: fg)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF22C55E).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text('+12% this week',
                        style: GoogleFonts.inter(
                            fontSize: 10, fontWeight: FontWeight.w700, color: const Color(0xFF16A34A))),
                  ),
                  const SizedBox(height: 24),
                  // Withdraw Button inside wallet section
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: fg,
                        foregroundColor: bg,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () { HapticFeedback.lightImpact(); },
                      child: Text('WITHDRAW TO BANK', style: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Upload To Marketplace Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: fg,
                  shadowColor: Colors.transparent,
                  side: BorderSide(color: fg.withOpacity(0.2), width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: _navigateToWorkshop,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.storefront_outlined, size: 18, color: fg),
                    const SizedBox(width: 8),
                    Text('UPLOAD TO MARKETPLACE', style: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 48),

            // Job & Sales History Section
            Text('JOB & SALES HISTORY', style: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 2.0, color: fg)),
            const SizedBox(height: 16),
            
            ListenableBuilder(
              listenable: AppSession.instance.salesHistoryNotifier,
              builder: (context, _) {
                final sales = AppSession.instance.salesHistoryNotifier.value;
                return Column(
                  children: [
                    if (sales.isNotEmpty) ...sales.map((s) => _jobTile(fg, bg, 'Photo Sold', 'Just now', '+\$${s['price']}')).toList(),
                    _jobTile(fg, bg, 'Standard Shoot', 'Mar 10, 2026', '+\$79'),
                    _jobTile(fg, bg, 'Portfolio Shoot', 'Mar 8, 2026', '+\$199'),
                    _jobTile(fg, bg, 'Quick Session', 'Mar 5, 2026', '+\$29'),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget _jobTile(Color fg, Color bg, String title, String date, String price) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fg.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fg.withOpacity(0.08)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w700, color: fg)),
              const SizedBox(height: 4),
              Text(date, style: GoogleFonts.inter(fontSize: 12, color: fg.withOpacity(0.5))),
            ],
          ),
          Text(price, style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF22C55E))),
        ],
      ),
    );
  }
}

// Same _ThemeToggle from home_screen just extracted here for simplicity
class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle();
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = Theme.of(context).colorScheme.onSurface;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        AppSession.instance.toggleTheme();
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, anim) => RotationTransition(
            turns: child.key == const ValueKey('d') ? Tween<double>(begin: 0.5, end: 1).animate(anim) : Tween<double>(begin: 0.5, end: 1).animate(anim),
            child: FadeTransition(opacity: anim, child: child)),
        child: Icon(
          isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          key: ValueKey(isDark ? 'd' : 'l'),
          size: 22,
          color: fg,
        ),
      ),
    );
  }
}
