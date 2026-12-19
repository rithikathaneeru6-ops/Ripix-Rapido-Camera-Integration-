import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/app_navigator.dart';
import '../services/fake_auth_service.dart';
import '../services/app_session.dart';
import '../login_screen.dart';

// ─────────────────────────────────────────────────────────────────
// Profile Screen
// ─────────────────────────────────────────────────────────────────
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  final _nameCtrl     = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _formKey      = GlobalKey<FormState>();

  DateTime? _dob;
  bool _saved = false;
  Uint8List? _localBytes;   // web-safe picked image
  String _remoteUrl = '';   // fallback network URL

  late final AnimationController _fadeCtrl;
  late final Animation<double>   _fadeAnim;

  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 480))..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    final s        = AppSession.instance;
    _nameCtrl.text = s.name;
    _dob           = s.dob;
    _remoteUrl     = s.imageUrl;
    // Restore bytes if available
    _localBytes    = s.imageBytesNotifier.value;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locationCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  // ── Age ─────────────────────────────────────────────────────────
  int? get _age {
    if (_dob == null) return null;
    final now = DateTime.now();
    int y = now.year - _dob!.year;
    if (now.month < _dob!.month || (now.month == _dob!.month && now.day < _dob!.day)) y--;
    return y;
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} / ${d.month.toString().padLeft(2, '0')} / ${d.year}';

  // ── Date Picker ─────────────────────────────────────────────────
  Future<void> _pickDOB() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(1995),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'SELECT DATE OF BIRTH',
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: isDark
              ? const ColorScheme.dark(
                  primary: Color(0xFFFFD600),
                  onPrimary: Color(0xFF0A0A0A),
                  surface: Color(0xFF1C1C1C),
                  onSurface: Colors.white)
              : const ColorScheme.light(
                  primary: Color(0xFF0A0A0A),
                  onPrimary: Colors.white,
                  surface: Colors.white,
                  onSurface: Color(0xFF0A0A0A)),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: isDark ? const Color(0xFFFFD600) : const Color(0xFF0A0A0A),
            ),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() { _dob = picked; _saved = false; });
  }

  // ── WhatsApp-style Photo Picker ──────────────────────────────────
  void _showPhotoPicker() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg  = isDark ? const Color(0xFF1C1C1C) : Colors.white;
    final fg  = isDark ? Colors.white             : Colors.black;
    final sub = isDark ? Colors.white60           : Colors.black45;

    showModalBottomSheet(
      context: context,
      backgroundColor: bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: fg.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
                child: Text('PROFILE PHOTO',
                    style: GoogleFonts.spaceGrotesk(
                        fontSize: 10, fontWeight: FontWeight.w800,
                        letterSpacing: 3, color: sub)),
              ),
              const Divider(height: 1),
              _SheetOption(
                icon: Icons.camera_alt_outlined,
                label: 'TAKE PHOTO',
                fg: fg,
                onTap: () async {
                  Navigator.pop(context);
                  final img = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
                  if (img != null) {
                    final bytes = await img.readAsBytes();
                    setState(() { _localBytes = bytes; _saved = false; });
                  }
                },
              ),
              _SheetOption(
                icon: Icons.photo_library_outlined,
                label: 'CHOOSE FROM GALLERY',
                fg: fg,
                onTap: () async {
                  Navigator.pop(context);
                  final img = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
                  if (img != null) {
                    final bytes = await img.readAsBytes();
                    setState(() { _localBytes = bytes; _saved = false; });
                  }
                },
              ),
              if (_localBytes != null || _remoteUrl.isNotEmpty)
                _SheetOption(
                  icon: Icons.delete_outline_rounded,
                  label: 'REMOVE PHOTO',
                  fg: const Color(0xFFEF4444),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() { _localBytes = null; _remoteUrl = ''; _saved = false; });
                  },
                ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  // ── Save ─────────────────────────────────────────────────────────
  // ── Location Suggestions ───────────────────────────────────────
  static final List<String> _locationSuggestions = [
    'Mumbai, Maharashtra',
    'Delhi, NCR',
    'Bangalore, Karnataka',
    'Hyderabad, Telangana',
    'Chennai, Tamil Nadu',
    'Kolkata, West Bengal',
  ];

  void _selectLocation(int index) {
    if (index < 0 || index >= _locationSuggestions.length) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _locationCtrl.text = _locationSuggestions[index];
      AppSession.instance.locationNotifier.value = _locationCtrl.text;
      _saved = false;
    });
  }

  void _showLocationSuggestions() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg  = isDark ? const Color(0xFF1C1C1C) : Colors.white;
    final fg  = isDark ? Colors.white             : Colors.black;

    showModalBottomSheet(
      context: context,
      backgroundColor: bg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (ctx) => RawKeyboardListener(
        focusNode: FocusNode()..requestFocus(),
        onKey: (event) {
          if (event is RawKeyDownEvent && event.logicalKey.keyLabel.isNotEmpty) {
            final key = event.logicalKey.keyLabel;
            final idx = int.tryParse(key);
            if (idx != null && idx > 0 && idx <= _locationSuggestions.length) {
              _selectLocation(idx - 1);
              Navigator.pop(ctx);
            }
          }
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text('SELECT LOCATION',
                      style: GoogleFonts.spaceGrotesk(
                          fontSize: 10, fontWeight: FontWeight.w800,
                          letterSpacing: 3, color: fg.withOpacity(0.5))),
                ),
                const SizedBox(height: 16),
                ...List.generate(_locationSuggestions.length, (i) => ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  onTap: () { _selectLocation(i); Navigator.pop(ctx); },
                  leading: Text('${i + 1}', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w900, color: const Color(0xFFFFD600))),
                  title: Text(_locationSuggestions[i], style: GoogleFonts.spaceGrotesk(fontSize: 14, color: fg)),
                  trailing: Icon(Icons.chevron_right_rounded, size: 18, color: fg.withOpacity(0.2)),
                )),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text('TIP: PRESS NUMERIC KEYS (1-6) TO SELECT QUICKLY',
                      style: GoogleFonts.spaceGrotesk(fontSize: 8, color: fg.withOpacity(0.3), fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.lightImpact();
    final s = AppSession.instance;
    s.name                       = _nameCtrl.text.trim();
    s.dob                        = _dob;
    s.imageBytesNotifier.value   = _localBytes;
    // Do not override imageUrl because the user no longer pastes an image address, 
    // it's strictly local photo bytes / picker now. We can keep old URL if user didn't pick anything new, 
    // or clear it if they did.
    if (_localBytes != null) s.imageUrl = '';

    // Update local state so it immediately reflects
    setState(() {
      _remoteUrl = s.imageUrl;
      _saved = true;
    });

    // Optionally Pop to dashboard only if everything is valid
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: const Color(0xFF0A0A0A),
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      content: Text('Profile saved!', style: GoogleFonts.spaceGrotesk(color: Colors.white)),
      duration: const Duration(seconds: 2),
    ));
    Navigator.of(context).pop();
  }

  // ── Sign Out ─────────────────────────────────────────────────────
  void _signOut() {
    AppSession.instance.clear();
    FakeAuthService.signOut();
    Navigator.of(context).pushAndRemoveUntil(
      CatPageRoute(page: const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg    = Theme.of(context).scaffoldBackgroundColor;
    final fg    = Theme.of(context).colorScheme.onSurface;
    final sub   = isDark ? Colors.white60 : const Color(0xFF555555);

    return Scaffold(
      backgroundColor: bg,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [

              // ── AppBar ──────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                color: fg.withValues(alpha: 0.07),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: fg.withValues(alpha: 0.12), width: 1),
                              ),
                              child: Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: fg),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text('PROFILE', style: GoogleFonts.playfairDisplay(
                          fontSize: 18, fontWeight: FontWeight.w700,
                          letterSpacing: 2, color: fg)),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),

              // ── Avatar (WhatsApp-style tap to change) ───────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: _showPhotoPicker,
                        child: Stack(
                          children: [
                            _buildAvatar(fg),
                            Positioned(
                              right: 0, bottom: 0,
                              child: Container(
                                width: 28, height: 28,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFD600),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: bg, width: 2),
                                ),
                                child: const Icon(Icons.camera_alt_rounded, size: 14, color: Color(0xFF0A0A0A)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Tap to change photo',
                          style: GoogleFonts.spaceGrotesk(
                              fontSize: 10, color: sub, letterSpacing: 1)),
                      const SizedBox(height: 8),
                      Text(
                        FakeAuthService.currentEmail ?? 'creator@ripix.com',
                        style: GoogleFonts.spaceGrotesk(fontSize: 12, color: sub, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      Container(width: 32, height: 2, color: fg),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),

              // ── Form ────────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        _sectionLabel('YOUR DETAILS', fg),
                        const SizedBox(height: 14),

                        // Name
                        _ProfileField(
                          controller: _nameCtrl,
                          label: 'FULL NAME',
                          icon: Icons.person_outline_rounded,
                          hint: 'e.g. Arjun Sharma',
                          isDark: isDark,
                          onChanged: (_) => setState(() => _saved = false),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Name cannot be empty.' : null,
                        ),

                        const SizedBox(height: 20),
                        _sectionLabel('DATE OF BIRTH', fg),
                        const SizedBox(height: 10),

                        // DOB Picker
                        GestureDetector(
                          onTap: _pickDOB,
                          child: Container(
                            width: double.infinity,
                            height: 58,
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1C1C1C) : Colors.white,
                              border: Border.all(color: fg, width: 1.5),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                Icon(Icons.cake_outlined, size: 18, color: sub),
                                const SizedBox(width: 12),
                                Text(
                                  _dob != null ? _fmt(_dob!) : 'Select date of birth',
                                  style: GoogleFonts.spaceGrotesk(
                                    fontSize: 14,
                                    fontWeight: _dob != null ? FontWeight.w600 : FontWeight.w400,
                                    color: _dob != null ? fg : sub,
                                  ),
                                ),
                                const Spacer(),
                                Icon(Icons.calendar_today_outlined, size: 16, color: sub),
                              ],
                            ),
                          ),
                        ),

                        // Age chip
                        if (_age != null) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFD600),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                child: Text('Age  $_age',
                                    style: GoogleFonts.spaceGrotesk(
                                        fontSize: 12, fontWeight: FontWeight.w800,
                                        color: const Color(0xFF0A0A0A), letterSpacing: 1)),
                              ),
                              const SizedBox(width: 8),
                              Text('auto‑calculated',
                                  style: GoogleFonts.spaceGrotesk(fontSize: 10, color: sub, letterSpacing: 1)),
                            ],
                          ),
                        ],

                        const SizedBox(height: 20),
                        _sectionLabel('LOCATION', fg),
                        const SizedBox(height: 10),

                        // Location Suggestions
                        GestureDetector(
                          onTap: _showLocationSuggestions,
                          child: AbsorbPointer(
                            child: _ProfileField(
                              controller: _locationCtrl,
                              label: 'TAP TO SELECT LOCATION',
                              icon: Icons.map_outlined,
                              hint: 'Select a city',
                              isDark: isDark,
                              onChanged: (_) {},
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),

              // ── Save ──────────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _ActionButton(
                    label: _saved ? '✓  PROFILE SAVED' : 'SAVE PROFILE',
                    variant: _ActionVariant.save,
                    onTap: _save,
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 14)),

              // ── Sign Out ──────────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _ActionButton(
                    label: 'SIGN OUT',
                    variant: _ActionVariant.signOut,
                    onTap: _signOut,
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 48)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text, Color fg) => Text(
        text,
        style: GoogleFonts.spaceGrotesk(
            fontSize: 9, fontWeight: FontWeight.w800,
            letterSpacing: 3, color: fg.withValues(alpha: 0.45)),
      );

  Widget _buildAvatar(Color fg) {
    final letter = _nameCtrl.text.trim().isNotEmpty
        ? _nameCtrl.text.trim()[0].toUpperCase() : 'R';

    Widget child;
    if (_localBytes != null) {
      child = Image.memory(_localBytes!, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _letterWidget(letter));
    } else if (_remoteUrl.isNotEmpty) {
      child = Image.network(_remoteUrl, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _letterWidget(letter));
    } else {
      child = _letterWidget(letter);
    }

    return Container(
      width: 88, height: 88,
      decoration: const BoxDecoration(color: Color(0xFF0A0A0A), shape: BoxShape.circle),
      child: ClipOval(child: child),
    );
  }

  Widget _letterWidget(String l) => Center(
      child: Text(l, style: GoogleFonts.spaceGrotesk(
          fontSize: 36, fontWeight: FontWeight.w900, color: Colors.white)));
}

// ─────────────────────────────────────────────────────────────────
// Bottom-sheet option row
// ─────────────────────────────────────────────────────────────────
class _SheetOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color fg;
  final VoidCallback onTap;

  const _SheetOption({required this.icon, required this.label, required this.fg, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      onTap: onTap,
      leading: Icon(icon, color: fg, size: 22),
      title: Text(label, style: GoogleFonts.spaceGrotesk(
          fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 1.5, color: fg)),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Profile input field — theme-aware
// ─────────────────────────────────────────────────────────────────
class _ProfileField extends StatelessWidget {
  final TextEditingController controller;
  final String label, hint;
  final IconData icon;
  final bool isDark;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;

  const _ProfileField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.isDark,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onSurface;
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: GoogleFonts.spaceGrotesk(fontSize: 14, fontWeight: FontWeight.w600, color: fg),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: GoogleFonts.spaceGrotesk(
            fontSize: 13, color: fg.withValues(alpha: 0.35), fontWeight: FontWeight.w400),
        labelStyle: GoogleFonts.spaceGrotesk(
            fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 2,
            color: fg.withValues(alpha: 0.50)),
        prefixIcon: Icon(icon, size: 18, color: fg.withValues(alpha: 0.55)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide(color: fg, width: 1.5)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide(color: fg, width: 2.5)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide(color: fg, width: 1.5)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide(color: fg, width: 2.5)),
        errorStyle: GoogleFonts.spaceGrotesk(fontSize: 11),
        filled: true,
        fillColor: isDark ? const Color(0xFF1C1C1C) : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      ),
      validator: validator,
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Action buttons — Save (neutral→green), Sign Out (neutral→red)
// ─────────────────────────────────────────────────────────────────
enum _ActionVariant { save, signOut }

class _ActionButton extends StatefulWidget {
  final String label;
  final _ActionVariant variant;
  final VoidCallback onTap;

  const _ActionButton({required this.label, required this.variant, required this.onTap});

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _isDown = false, _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final fg      = Theme.of(context).colorScheme.onSurface;
    final scaffBg = Theme.of(context).scaffoldBackgroundColor;
    final pressed = _isDown || _isHovered;

    Color bg, textColor, borderColor;

    if (widget.variant == _ActionVariant.signOut) {
      // Red on hover, neutral outline otherwise
      bg          = pressed ? const Color(0xFFEF4444) : scaffBg;
      textColor   = pressed ? Colors.white : fg;
      borderColor = pressed ? const Color(0xFFDC2626) : fg;
    } else {
      // Save: filled by default, green on hover
      bg          = pressed ? const Color(0xFF22C55E) : fg;
      textColor   = pressed ? Colors.white : scaffBg;
      borderColor = pressed ? const Color(0xFF16A34A) : fg;
    }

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
          height: 58,
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: borderColor, width: 2),
          ),
          child: Center(
            child: Text(
              widget.label,
              style: GoogleFonts.spaceGrotesk(
                  fontSize: 13, fontWeight: FontWeight.w900,
                  letterSpacing: 4, color: textColor),
            ),
          ),
        ),
      ),
    );
  }
}
