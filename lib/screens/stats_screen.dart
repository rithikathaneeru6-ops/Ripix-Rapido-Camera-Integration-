import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_navigator.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  static const List<_StatCard> _stats = [
    _StatCard(label: 'SHOOTS DONE', value: '0', icon: Icons.camera_alt_outlined),
    _StatCard(label: 'HOURS SHOT', value: '0h', icon: Icons.timer_outlined),
    _StatCard(label: 'CLIENT RATING', value: '—', icon: Icons.star_border_rounded),
    _StatCard(label: 'FRAMES CAPTURED', value: '0', icon: Icons.camera_alt_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mintBg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──────────────────────────────────────────
              Text(
                'YOUR',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 3.5,
                  color: Colors.black45,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'PERFORMANCE',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                  color: Colors.black,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Track every session, frame by frame.',
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 13,
                  color: Colors.black45,
                ),
              ),

              Container(
                  margin: const EdgeInsets.symmetric(vertical: 28),
                  height: 1,
                  color: Colors.black12),

              // ── Stat Grid ───────────────────────────────────────
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.1,
                children: _stats.map((s) => _StatTile(stat: s)).toList(),
              ),

              const SizedBox(height: 28),

              // ── Activity Banner ─────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                color: Colors.black,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 20),
                    const SizedBox(height: 12),
                    Text(
                      'START YOUR\nFIRST SHOOT',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your performance data appears\nafter your first completed session.',
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 12,
                        color: Colors.white54,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final _StatCard stat;
  const _StatTile({required this.stat});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black12, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(stat.icon, size: 22, color: Colors.black),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stat.value,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Colors.black,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                stat.label,
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.0,
                  color: Colors.black45,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard {
  final String label;
  final String value;
  final IconData icon;
  const _StatCard({required this.label, required this.value, required this.icon});
}
