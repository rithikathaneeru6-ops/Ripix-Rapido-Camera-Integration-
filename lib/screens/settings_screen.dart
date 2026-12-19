import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_navigator.dart';
import '../services/app_session.dart';
import '../services/fake_auth_service.dart';
import '../login_screen.dart';
import 'profile_screen.dart';
import 'support_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications   = true;
  bool _locationAccess  = true;
  bool _autoAcceptMatch = false;

  // ── Sign Out ───────────────────────────────────────────────────
  void _signOut() {
    AppSession.instance.clear();
    FakeAuthService.signOut();
    Navigator.of(context).pushAndRemoveUntil(
      CatPageRoute(page: const LoginScreen()),
      (_) => false,
    );
  }

  // ── Info Dialogs ───────────────────────────────────────────────
  void _showHelpFaq(BuildContext context) {
    _showInfoDialog(
      context: context,
      title: 'HELP & FAQ',
      icon: Icons.help_outline_rounded,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _faqItem('How do I book a photographer?',
              'Tap "Start Shoot" on the Home tab, select your shoot type, and confirm a nearby creator.'),
          _faqItem('Is Ripix free to use?',
              'Browsing and matching are free. Payment happens directly with the creator after confirming a session.'),
          _faqItem('Can I cancel a session?',
              'Yes — sessions can be cancelled up to 2 hours before the scheduled time at no charge.'),
          _faqItem('How do I update my profile photo?',
              'Go to Profile → tap your avatar → choose Camera or Gallery.'),
          _faqItem('What if I have a dispute?',
              'Contact support at support@ripix.in — we respond within 24 hours.'),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    _showInfoDialog(
      context: context,
      title: 'PRIVACY POLICY',
      icon: Icons.policy_outlined,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _policySection('1. Data We Collect',
              'We collect your name, email address, date of birth, location, and profile photo to personalise your Ripix experience.'),
          _policySection('2. How We Use Your Data',
              'Your data is used solely to match you with photographers and improve the platform. We never sell your personal information to third parties.'),
          _policySection('3. Camera & Location',
              'Camera access is used only during active shoot sessions. Location is used to find nearby creators and is never stored beyond the session.'),
          _policySection('4. Data Retention',
              'Account data is retained until you delete your account. You may request deletion at any time by contacting support@ripix.in.'),
          _policySection('5. Security',
              'All data is encrypted in transit (TLS 1.3) and at rest (AES-256). We undergo regular third-party security audits.'),
          _policySection('6. Contact',
              'For privacy concerns: privacy@ripix.in\nRegistered address: Ripix Technologies Pvt. Ltd., Mumbai, Maharashtra, India.'),
        ],
      ),
    );
  }

  void _showAppVersion(BuildContext context) {
    final fg  = Theme.of(context).colorScheme.onSurface;
    final sub = Theme.of(context).brightness == Brightness.dark
        ? Colors.white60 : Colors.black54;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: Row(
          children: [
            Icon(Icons.info_outline_rounded, color: fg, size: 20),
            const SizedBox(width: 10),
            Text('APP VERSION',
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 14, fontWeight: FontWeight.w900,
                    letterSpacing: 3, color: fg)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(width: double.infinity, height: 1,
                color: fg.withValues(alpha: 0.12)),
            const SizedBox(height: 20),
            _versionRow('App Name',    'Ripix', fg, sub),
            _versionRow('Version',    '1.0.0',  fg, sub),
            _versionRow('Build',      '1',      fg, sub),
            _versionRow('Released',   'March 2026', fg, sub),
            _versionRow('Platform',   _platformName(), fg, sub),
            _versionRow('Developer',  'Ripix Technologies Pvt. Ltd.', fg, sub),
            _versionRow('Contact',    'support@ripix.in', fg, sub),
            const SizedBox(height: 16),
            Container(width: double.infinity, height: 1,
                color: fg.withValues(alpha: 0.12)),
            const SizedBox(height: 12),
            Text('© 2026 Ripix. All rights reserved.',
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 10, color: sub, letterSpacing: 0.5)),
          ],
        ),
        actions: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              color: fg,
              child: Text('CLOSE', style: GoogleFonts.spaceGrotesk(
                  fontSize: 11, fontWeight: FontWeight.w800,
                  letterSpacing: 3, color: Theme.of(context).scaffoldBackgroundColor)),
            ),
          ),
        ],
      ),
    );
  }

  String _platformName() {
    try {
      if (Platform.isAndroid) return 'Android';
      if (Platform.isIOS) return 'iOS';
      if (Platform.isWindows) return 'Windows';
      if (Platform.isMacOS) return 'macOS';
      if (Platform.isLinux) return 'Linux';
    } catch (_) {}
    return 'Web / Unknown';
  }

  Widget _versionRow(String label, String value, Color fg, Color sub) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 90,
                child: Text(label,
                    style: GoogleFonts.spaceGrotesk(
                        fontSize: 11, color: sub, fontWeight: FontWeight.w600))),
            Expanded(child: Text(value,
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 11, color: fg, fontWeight: FontWeight.w700))),
          ],
        ),
      );

  // ── Generic info dialog ────────────────────────────────────────
  void _showInfoDialog({
    required BuildContext context,
    required String title,
    required IconData icon,
    required Widget content,
  }) {
    final fg = Theme.of(context).colorScheme.onSurface;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: Row(
          children: [
            Icon(icon, color: fg, size: 20),
            const SizedBox(width: 10),
            Text(title,
                style: GoogleFonts.spaceGrotesk(
                    fontSize: 13, fontWeight: FontWeight.w900,
                    letterSpacing: 3, color: fg)),
          ],
        ),
        content: SingleChildScrollView(child: content),
        actions: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              color: fg,
              child: Text('CLOSE', style: GoogleFonts.spaceGrotesk(
                  fontSize: 11, fontWeight: FontWeight.w800,
                  letterSpacing: 3, color: Theme.of(context).scaffoldBackgroundColor)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _faqItem(String q, String a) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Builder(builder: (ctx) {
        final fg  = Theme.of(ctx).colorScheme.onSurface;
        final sub = Theme.of(ctx).brightness == Brightness.dark
            ? Colors.white60 : Colors.black54;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(q, style: GoogleFonts.spaceGrotesk(
              fontSize: 13, fontWeight: FontWeight.w700, color: fg)),
          const SizedBox(height: 4),
          Text(a, style: GoogleFonts.spaceGrotesk(
              fontSize: 12, color: sub, height: 1.5)),
        ]);
      }),
    );
  }

  Widget _policySection(String heading, String body) => Builder(
        builder: (ctx) {
          final fg  = Theme.of(ctx).colorScheme.onSurface;
          final sub = Theme.of(ctx).brightness == Brightness.dark
              ? Colors.white60 : Colors.black54;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(heading, style: GoogleFonts.spaceGrotesk(
                  fontSize: 12, fontWeight: FontWeight.w800, color: fg, letterSpacing: 0.5)),
              const SizedBox(height: 4),
              Text(body, style: GoogleFonts.spaceGrotesk(
                  fontSize: 12, color: sub, height: 1.55)),
            ]),
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg     = Theme.of(context).scaffoldBackgroundColor;
    final fg     = Theme.of(context).colorScheme.onSurface;
    final sub    = isDark ? Colors.white60 : const Color(0xFF555555);
    final border = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.black.withValues(alpha: 0.10);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Header ────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('YOUR',
                        style: GoogleFonts.spaceGrotesk(
                            fontSize: 11, fontWeight: FontWeight.w700,
                            letterSpacing: 3.5, color: sub)),
                    const SizedBox(height: 4),
                    Text('SETTINGS',
                        style: GoogleFonts.spaceGrotesk(
                            fontSize: 36, fontWeight: FontWeight.w900,
                            letterSpacing: -1.0, color: fg, height: 1.0)),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Profile Card — synced from AppSession ─────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: GestureDetector(
                  onTap: () => catNavigateTo(context, const ProfileScreen()),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    color: fg,
                    child: ListenableBuilder(
                      listenable: Listenable.merge([
                        AppSession.instance.nameNotifier,
                        AppSession.instance.imageUrlNotifier,
                        AppSession.instance.imageBytesNotifier,
                      ]),
                      builder: (_, __) {
                        final name     = AppSession.instance.name;
                        final imageUrl = AppSession.instance.imageUrl;
                        final bytes    = AppSession.instance.imageBytesNotifier.value;
                        return Row(
                          children: [
                            Container(
                              width: 52, height: 52,
                              decoration: BoxDecoration(
                                color: bg,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.25), width: 1.5),
                              ),
                              child: ClipOval(child: _buildSettingsAvatar(imageUrl, bytes, name, bg)),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name.isNotEmpty ? name : 'Your Account',
                                    style: GoogleFonts.playfairDisplay(
                                        fontSize: 15, fontWeight: FontWeight.w700,
                                        color: bg),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    FakeAuthService.currentEmail ?? 'Tap to edit profile',
                                    style: GoogleFonts.inter(
                                        fontSize: 11, color: bg.withValues(alpha: 0.55)),
                                  ),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded,
                                color: bg.withValues(alpha: 0.4)),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ── Preferences ───────────────────────────────────
              _SectionHeader(label: 'PREFERENCES', fg: sub),
              _ToggleTile(
                icon: Icons.notifications_outlined,
                title: 'Push Notifications',
                subtitle: 'Alerts when a photographer is found',
                value: _notifications,
                fg: fg, border: border,
                onChanged: (v) => setState(() => _notifications = v),
              ),
              _ToggleTile(
                icon: Icons.location_on_outlined,
                title: 'Location Access',
                subtitle: 'Required for photographer matching',
                value: _locationAccess,
                fg: fg, border: border,
                onChanged: (v) => setState(() => _locationAccess = v),
              ),
              _ToggleTile(
                icon: Icons.bolt_outlined,
                title: 'Auto-Accept Match',
                subtitle: 'Instantly confirm the first result',
                value: _autoAcceptMatch,
                fg: fg, border: border,
                onChanged: (v) => setState(() => _autoAcceptMatch = v),
              ),

              const SizedBox(height: 8),

              // ── Support ───────────────────────────────────────
              _SectionHeader(label: 'SUPPORT', fg: sub),
              _TapTile(
                icon: Icons.help_outline_rounded,
                title: 'Help & FAQ',
                subtitle: 'Answers to common questions',
                fg: fg, border: border,
                onTap: () => _showHelpFaq(context),
              ),
              _TapTile(
                icon: Icons.support_agent_rounded,
                title: 'Live Support Chat',
                subtitle: 'Message our customer care team',
                fg: fg, border: border,
                onTap: () => catNavigateTo(context, const SupportScreen()),
              ),
              _TapTile(
                icon: Icons.policy_outlined,
                title: 'Privacy Policy',
                subtitle: 'How we handle your data',
                fg: fg, border: border,
                onTap: () => _showPrivacyPolicy(context),
              ),
              _TapTile(
                icon: Icons.info_outline_rounded,
                title: 'App Version',
                subtitle: 'Ripix v1.0.0 — Build 1',
                fg: fg, border: border,
                onTap: () => _showAppVersion(context),
              ),

              const SizedBox(height: 32),

              // ── Sign Out ──────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: _SignOutButton(onTap: _signOut),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsAvatar(String imageUrl, Uint8List? bytes, String name, Color bg) {
    final letter = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final textWidget = Center(child: Text(letter,
        style: GoogleFonts.spaceGrotesk(
            fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)));

    if (bytes != null) {
      return Image.memory(bytes, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => textWidget);
    }
    if (imageUrl.isEmpty) return textWidget;
    return Image.network(imageUrl, fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => textWidget);
  }
}

// ─────────────────────────────────────────────────────────────────
// Section Header
// ─────────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String label;
  final Color fg;
  const _SectionHeader({required this.label, required this.fg});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(28, 8, 28, 8),
        child: Text(label,
            style: GoogleFonts.spaceGrotesk(
                fontSize: 9, fontWeight: FontWeight.w700,
                letterSpacing: 3.5, color: fg)),
      );
}

// ─────────────────────────────────────────────────────────────────
// Toggle Tile
// ─────────────────────────────────────────────────────────────────
class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool value;
  final Color fg, border;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.fg,
    required this.border,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(28, 0, 28, 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(border: Border.all(color: border, width: 1)),
      child: Row(
        children: [
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: 14),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: GoogleFonts.spaceGrotesk(
                  fontSize: 13, fontWeight: FontWeight.w700, color: fg)),
              Text(subtitle, style: GoogleFonts.spaceGrotesk(
                  fontSize: 10, color: fg.withValues(alpha: 0.45))),
            ],
          )),
          Transform.scale(
            scale: 0.85,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeColor: const Color(0xFFFFD600),
              activeTrackColor: const Color(0xFF0A0A0A),
              inactiveThumbColor: fg.withValues(alpha: 0.4),
              inactiveTrackColor: border,
              trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Tap Tile
// ─────────────────────────────────────────────────────────────────
class _TapTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Color fg, border;
  final VoidCallback onTap;

  const _TapTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.fg,
    required this.border,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(28, 0, 28, 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(border: Border.all(color: border, width: 1)),
        child: Row(
          children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(width: 14),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.spaceGrotesk(
                    fontSize: 13, fontWeight: FontWeight.w700, color: fg)),
                Text(subtitle, style: GoogleFonts.spaceGrotesk(
                    fontSize: 10, color: fg.withValues(alpha: 0.45))),
              ],
            )),
            Icon(Icons.chevron_right_rounded, size: 18, color: fg.withValues(alpha: 0.35)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Sign Out Button — red on hover
// ─────────────────────────────────────────────────────────────────
class _SignOutButton extends StatefulWidget {
  final VoidCallback onTap;
  const _SignOutButton({required this.onTap});

  @override
  State<_SignOutButton> createState() => _SignOutButtonState();
}

class _SignOutButtonState extends State<_SignOutButton> {
  bool _isHovered = false, _isDown = false;

  @override
  Widget build(BuildContext context) {
    final fg      = Theme.of(context).colorScheme.onSurface;
    final scaffBg = Theme.of(context).scaffoldBackgroundColor;
    final pressed = _isDown || _isHovered;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit:  (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown:   (_) => setState(() => _isDown = true),
        onTapUp:     (_) { setState(() => _isDown = false); widget.onTap(); },
        onTapCancel: ()  => setState(() => _isDown = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: double.infinity,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color:  pressed ? const Color(0xFFEF4444) : scaffBg,
            border: Border.all(
                color: pressed ? const Color(0xFFDC2626) : fg.withValues(alpha: 0.2),
                width: 1.5),
          ),
          child: Text('SIGN OUT',
              style: GoogleFonts.spaceGrotesk(
                  fontSize: 12, fontWeight: FontWeight.w800,
                  letterSpacing: 3.0,
                  color: pressed ? Colors.white : fg)),
        ),
      ),
    );
  }
}
