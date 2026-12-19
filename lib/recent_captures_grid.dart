import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RecentCapturesGrid extends StatelessWidget {
  const RecentCapturesGrid({super.key});

  static final List<Map<String, String>> _defaultItems = [
    {'id': 'c1', 'title': 'STREET VIBE', 'asset': 'assets/images/kitten_street.png', 'price': '₹499'},
    {'id': 'c2', 'title': 'PORTRAIT MODE', 'asset': 'assets/images/kitten_portrait.png', 'price': '₹799'},
    {'id': 'c3', 'title': 'GOLDEN HOUR', 'asset': 'assets/images/kitten_golden.png', 'price': '₹299'},
    {'id': 'c4', 'title': 'URBAN EXPLORE', 'asset': 'assets/images/kitten_urban.png', 'price': '₹899'},
    {'id': 'c5', 'title': 'NIGHT VISION', 'asset': 'assets/images/kitten_night.png', 'price': '₹149'},
    {'id': 'c6', 'title': 'FASHION WEEK', 'asset': 'assets/images/kitten_fashion.png', 'price': '₹1299'},
  ];

  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onSurface;

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _defaultItems.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 24,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) {
        final item = _defaultItems[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: fg.withOpacity(0.05),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Image.asset(item['asset']!, fit: BoxFit.cover),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(item['title']!, 
              style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2.5, color: fg)),
            const SizedBox(height: 2),
            Text('CURATED BY SYSTEM', 
              style: GoogleFonts.inter(fontSize: 8, color: fg.withOpacity(0.4), letterSpacing: 1, fontWeight: FontWeight.w700)),
          ],
        );
      },
    );
  }
}
