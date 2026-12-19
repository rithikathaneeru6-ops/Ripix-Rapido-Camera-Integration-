import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/app_session.dart';

class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onSurface;
    final bg = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('MY PURCHASED', style: GoogleFonts.spaceGrotesk(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 3.5, color: fg.withOpacity(0.5))),
                    const SizedBox(height: 4),
                    Text('PHOTOS', style: GoogleFonts.playfairDisplay(fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -1.0, color: fg, height: 1.0)),
                  ],
                ),
              ),
            ),

            // Divider
            SliverToBoxAdapter(
              child: Container(margin: const EdgeInsets.fromLTRB(28, 24, 28, 0), height: 1, color: fg.withOpacity(0.12)),
            ),

            // Photos Grid
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: ValueListenableBuilder<List<Map<String, dynamic>>>(
                  valueListenable: AppSession.instance.purchasedItemsNotifier,
                  builder: (context, items, _) {
                    if (items.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(48),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.photo_library_outlined, size: 48, color: fg.withOpacity(0.12)),
                            const SizedBox(height: 16),
                            Text('NO PURCHASES YET', style: GoogleFonts.spaceGrotesk(fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 3.0, color: fg.withOpacity(0.3))),
                            const SizedBox(height: 8),
                            Text('Buy photos from the marketplace to build your collection', textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 12, color: fg.withOpacity(0.4))),
                          ],
                        ),
                      );
                    }

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: items.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.82,
                      ),
                      itemBuilder: (context, i) {
                        final item = items[i];
                        return Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: fg.withOpacity(0.12)),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(3), topRight: Radius.circular(3)),
                                  child: Image.network(
                                    item['imageUrl'] ?? '',
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(color: fg.withOpacity(0.05), child: Icon(Icons.image, color: fg.withOpacity(0.2))),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text((item['title'] ?? 'Photo').toString().toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.spaceGrotesk(fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.0, color: fg)),
                                    const SizedBox(height: 4),
                                    Text('By ${item['photographerName']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inter(fontSize: 8, color: fg.withOpacity(0.5))),
                                  ],
                                ),
                              )
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
