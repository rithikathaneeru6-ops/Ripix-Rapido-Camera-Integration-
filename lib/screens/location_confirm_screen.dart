import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/shoot_plan.dart';
import '../utils/app_navigator.dart';
import 'search_screen.dart';

// ─────────────────────────────────────────────────────────────────
// Location Confirmation Screen
// Shows Google Map, pins the user's real GPS location,
// lets them confirm before starting the photographer search.
// ─────────────────────────────────────────────────────────────────
class LocationConfirmScreen extends StatefulWidget {
  final ShootPlan selectedPlan;
  const LocationConfirmScreen({super.key, required this.selectedPlan});

  @override
  State<LocationConfirmScreen> createState() => _LocationConfirmScreenState();
}

class _LocationConfirmScreenState extends State<LocationConfirmScreen>
    with SingleTickerProviderStateMixin {
  GoogleMapController? _mapController;

  // Default: Mumbai — overridden by real GPS
  LatLng _location = const LatLng(19.0760, 72.8777);
  String _address  = 'Locating…';
  bool   _error    = false;
  bool   _locating = false;
  bool   _isPlatformInitialized = false;

  late final AnimationController _cardCtrl;
  late final Animation<Offset>   _cardSlide;
  late final Animation<double>   _cardFade;

  static final List<Map<String, dynamic>> _suggestions = [
    {'name': 'Mumbai, Maharashtra',   'lat': 19.0760, 'lng': 72.8777},
    {'name': 'Delhi, NCR',           'lat': 28.6139, 'lng': 77.2090},
    {'name': 'Bangalore, Karnataka', 'lat': 12.9716, 'lng': 77.5946},
    {'name': 'Hyderabad, Telangana', 'lat': 17.3850, 'lng': 78.4867},
    {'name': 'Chennai, Tamil Nadu',  'lat': 13.0827, 'lng': 80.2707},
    {'name': 'Kolkata, West Bengal', 'lat': 22.5726, 'lng': 88.3639},
  ];

  @override
  void initState() {
    super.initState();
    _cardCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _cardSlide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _cardCtrl, curve: Curves.easeOut));
    _cardFade  = CurvedAnimation(parent: _cardCtrl, curve: Curves.easeIn);
    _cardCtrl.forward();

    _locating = false; // Disable auto-locating
    _address = 'Select a location';

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _isPlatformInitialized = true);
    });
  }

  void _selectSuggestion(int i) {
    if (i < 0 || i >= _suggestions.length) return;
    final item = _suggestions[i];
    HapticFeedback.mediumImpact();
    setState(() {
      _location = LatLng(item['lat'], item['lng']);
      _address  = item['name'];
      _locating = false;
      _error    = false;
    });
    _mapController?.animateCamera(CameraUpdate.newLatLngZoom(_location, 14.5));
  }

  void _showSuggestions() {
    final fg = Theme.of(context).colorScheme.onSurface;
    final bg = Theme.of(context).scaffoldBackgroundColor;

    showModalBottomSheet(
      context: context,
      backgroundColor: bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (ctx) => RawKeyboardListener(
        focusNode: FocusNode()..requestFocus(),
        onKey: (event) {
          if (event is RawKeyDownEvent && event.logicalKey.keyLabel.isNotEmpty) {
            final key = event.logicalKey.keyLabel;
            final idx = int.tryParse(key);
            if (idx != null && idx > 0 && idx <= _suggestions.length) {
              _selectSuggestion(idx - 1);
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
                  child: Text('SUGGESTED CITIES',
                      style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 3, color: fg.withOpacity(0.5))),
                ),
                const SizedBox(height: 16),
                ...List.generate(_suggestions.length, (i) => ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  onTap: () { _selectSuggestion(i); Navigator.pop(ctx); },
                  leading: Text('${i + 1}', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w900, color: const Color(0xFFFFD600))),
                  title: Text(_suggestions[i]['name'], style: GoogleFonts.spaceGrotesk(fontSize: 14, color: fg)),
                  trailing: Icon(Icons.chevron_right_rounded, size: 18, color: fg.withOpacity(0.2)),
                )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onConfirm() {
    HapticFeedback.mediumImpact();
    Navigator.of(context).pushReplacement(
      CatPageRoute(page: SearchScreen(selectedPlan: widget.selectedPlan)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg     = Theme.of(context).scaffoldBackgroundColor;
    final fg     = Theme.of(context).colorScheme.onSurface;
    final sub    = isDark ? Colors.white54 : Colors.black45;
    final surf   = isDark ? const Color(0xFF1A1A1A) : Colors.white;

    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        children: [

          // ── Google Map with Fixed Height Container ──────────────────
          Positioned(
            top: 0, left: 0, right: 0,
            child: SizedBox(
              height: 480, // Fixed height as requested
              child: _isPlatformInitialized 
                ? GoogleMap(
                    initialCameraPosition: CameraPosition(target: _location, zoom: 14.0),
                    onMapCreated: (ctrl) => _mapController = ctrl,
                    onCameraMove: (pos) => setState(() => _location = pos.target),
                    myLocationEnabled: false,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    mapToolbarEnabled: false,
                    style: isDark ? _darkMapStyle : null,
                  )
                : Container(
                    color: surf,
                    child: Center(child: _SpinIcon(fg: fg)),
                  ),
            ),
          ),

          // ── Crosshair pin in center of the map area ──────────────
          Positioned(
            top: 240 - 26, // Center of 480 minus offset for pin height
            left: 0, right: 0,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFD600),
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 12, offset: Offset(0, 4))],
                    ),
                    child: const Icon(Icons.camera_alt_rounded, size: 22, color: Color(0xFF0A0A0A)),
                  ),
                  CustomPaint(size: const Size(14, 8), painter: _PinTailPainter()),
                ],
              ),
            ),
          ),

          // ── Glass AppBar overlay ──────────────────────────────
          Positioned(
            top: 0, left: 0, right: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  color: bg.withValues(alpha: 0.80),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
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
                                    color: fg.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: fg.withValues(alpha: 0.14)),
                                  ),
                                  child: Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: fg),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('CONFIRM LOCATION',
                                  style: GoogleFonts.spaceGrotesk(
                                      fontSize: 10, fontWeight: FontWeight.w800,
                                      letterSpacing: 3, color: sub)),
                              Text(widget.selectedPlan.name,
                                  style: GoogleFonts.playfairDisplay(
                                      fontSize: 18, fontWeight: FontWeight.w700, color: fg)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Bottom card — location + confirm ─────────────────
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: SlideTransition(
              position: _cardSlide,
              child: FadeTransition(
                opacity: _cardFade,
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: surf.withValues(alpha: 0.96),
                        border: Border(top: BorderSide(color: fg.withValues(alpha: 0.12), width: 1)),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFD600),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(widget.selectedPlan.icon, size: 12, color: const Color(0xFF0A0A0A)),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${widget.selectedPlan.name}  ·  ${widget.selectedPlan.duration}  ·  ${widget.selectedPlan.price}',
                                      style: GoogleFonts.spaceGrotesk(
                                          fontSize: 10, fontWeight: FontWeight.w800,
                                          color: const Color(0xFF0A0A0A), letterSpacing: 1.2),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),
                              Row(
                                children: [
                                  Container(
                                    width: 40, height: 40,
                                    decoration: BoxDecoration(
                                      color: fg.withValues(alpha: 0.07),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(_error
                                            ? Icons.location_off_outlined
                                            : Icons.location_on_rounded,
                                            size: 20,
                                            color: _error ? const Color(0xFFEF4444) : fg),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('YOUR LOCATION',
                                            style: GoogleFonts.spaceGrotesk(
                                                fontSize: 9, fontWeight: FontWeight.w700,
                                                letterSpacing: 2.5, color: sub)),
                                        const SizedBox(height: 2),
                                        Text(_address,
                                            style: GoogleFonts.inter(
                                                fontSize: 13, fontWeight: FontWeight.w600,
                                                color: fg),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis),
                                      ],
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: _showSuggestions,
                                    child: Container(
                                      width: 36, height: 36,
                                      decoration: BoxDecoration(
                                        color: fg.withValues(alpha: 0.07),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(Icons.search_rounded, size: 18, color: fg),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text('Move the map to adjust your pickup point',
                                  style: GoogleFonts.inter(fontSize: 11, color: sub)),
                              const SizedBox(height: 20),
                              _ConfirmButton(
                                  loading: false,
                                  onTap: _onConfirm),
                            ],
                          ),
                        ),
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

  // ── Dark map JSON ──────────────────────────────────────────────
  static const String _darkMapStyle = '[{"elementType":"geometry","stylers":[{"color":"#212121"}]},{"elementType":"labels.icon","stylers":[{"visibility":"off"}]},{"elementType":"labels.text.fill","stylers":[{"color":"#757575"}]},{"elementType":"labels.text.stroke","stylers":[{"color":"#212121"}]},{"featureType":"administrative","elementType":"geometry","stylers":[{"color":"#757575"}]},{"featureType":"administrative.country","elementType":"labels.text.fill","stylers":[{"color":"#9e9e9e"}]},{"featureType":"administrative.land_parcel","stylers":[{"visibility":"off"}]},{"featureType":"administrative.locality","elementType":"labels.text.fill","stylers":[{"color":"#bdbdbd"}]},{"featureType":"poi","elementType":"labels.text.fill","stylers":[{"color":"#757575"}]},{"featureType":"poi.park","elementType":"geometry","stylers":[{"color":"#181818"}]},{"featureType":"poi.park","elementType":"labels.text.fill","stylers":[{"color":"#616161"}]},{"featureType":"poi.park","elementType":"labels.text.stroke","stylers":[{"color":"#1b1b1b"}]},{"featureType":"road","elementType":"geometry.fill","stylers":[{"color":"#2c2c2c"}]},{"featureType":"road","elementType":"labels.text.fill","stylers":[{"color":"#8a8a8a"}]},{"featureType":"road.arterial","elementType":"geometry","stylers":[{"color":"#373737"}]},{"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#3c3c3c"}]},{"featureType":"road.highway.controlled_access","elementType":"geometry","stylers":[{"color":"#4e4e4e"}]},{"featureType":"road.local","elementType":"labels.text.fill","stylers":[{"color":"#616161"}]},{"featureType":"transit","elementType":"labels.text.fill","stylers":[{"color":"#757575"}]},{"featureType":"water","elementType":"geometry","stylers":[{"color":"#000000"}]},{"featureType":"water","elementType":"labels.text.fill","stylers":[{"color":"#3d3d3d"}]}]';
}

// ─────────────────────────────────────────────────────────────────
// Spinning location indicator
// ─────────────────────────────────────────────────────────────────
class _SpinIcon extends StatefulWidget {
  final Color fg;
  const _SpinIcon({required this.fg});
  @override
  State<_SpinIcon> createState() => _SpinIconState();
}

class _SpinIconState extends State<_SpinIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  @override void initState() { super.initState(); _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(); }
  @override void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => RotationTransition(
      turns: _c,
      child: Icon(Icons.refresh_rounded, size: 20, color: widget.fg.withValues(alpha: 0.6)));
}

// ─────────────────────────────────────────────────────────────────
// Confirm button — green on press
// ─────────────────────────────────────────────────────────────────
class _ConfirmButton extends StatefulWidget {
  final bool loading;
  final VoidCallback onTap;
  const _ConfirmButton({required this.loading, required this.onTap});
  @override State<_ConfirmButton> createState() => _ConfirmButtonState();
}

class _ConfirmButtonState extends State<_ConfirmButton> {
  bool _down = false, _hover = false;

  @override
  Widget build(BuildContext context) {
    final fg      = Theme.of(context).colorScheme.onSurface;
    final scaffBg = Theme.of(context).scaffoldBackgroundColor;
    final pressed = _down || _hover;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit:  (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTapDown:   (_) => setState(() => _down = true),
        onTapUp:     (_) { setState(() => _down = false); widget.onTap(); },
        onTapCancel: ()  => setState(() => _down = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: double.infinity, height: 58,
          decoration: BoxDecoration(
            color: widget.loading
                ? fg.withValues(alpha: 0.25)
                : pressed ? const Color(0xFF22C55E) : fg,
            borderRadius: BorderRadius.circular(0),
          ),
          child: Center(
            child: widget.loading
                ? Row(mainAxisSize: MainAxisSize.min, children: [
                    SizedBox(width: 18, height: 18,
                        child: CircularProgressIndicator(color: scaffBg, strokeWidth: 2)),
                    const SizedBox(width: 12),
                    Text('GETTING YOUR LOCATION…',
                        style: GoogleFonts.spaceGrotesk(fontSize: 11, fontWeight: FontWeight.w700,
                            letterSpacing: 2, color: scaffBg)),
                  ])
                : Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.check_rounded, size: 18, color: scaffBg),
                    const SizedBox(width: 10),
                    Text('CONFIRM & FIND PHOTOGRAPHER',
                        style: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w900,
                            letterSpacing: 2, color: scaffBg)),
                  ]),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Pin tail triangle painter
// ─────────────────────────────────────────────────────────────────
class _PinTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFFFD600)..style = PaintingStyle.fill;
    final path  = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }
  @override bool shouldRepaint(_) => false;
}
