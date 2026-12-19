import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/app_session.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  static final List<Map<String, dynamic>> _stockItems = [
    {
      'id': 'm1',
      'photographerName': 'Studio Alpha',
      'imageUrl': 'https://images.unsplash.com/photo-1516214104703-d250780282bf?w=800&auto=format&fit=crop',
      'price': 15.0,
      'title': 'Minimalist Setup',
      'category': 'Architecture'
    },
    {
      'id': 'm2',
      'photographerName': 'Aryan K.',
      'imageUrl': 'https://images.unsplash.com/photo-1542038784456-1ea8e935640e?w=800&auto=format&fit=crop',
      'price': 25.0,
      'title': 'Light & Shadow',
      'category': 'Art'
    },
    {
      'id': 'm3',
      'photographerName': 'Creative Co',
      'imageUrl': 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=800&auto=format&fit=crop',
      'price': 40.0,
      'title': 'Monochrome Space',
      'category': 'Interior'
    },
    {
      'id': 'm4',
      'photographerName': 'Vikram S.',
      'imageUrl': 'https://images.unsplash.com/photo-1506748686214-e9df14d4d9d0?w=800&auto=format&fit=crop',
      'price': 10.0,
      'title': 'Abstract Lines',
      'category': 'Nature'
    },
    {
      'id': 'm5',
      'photographerName': 'Zoya',
      'imageUrl': 'https://images.unsplash.com/photo-1550684848-fac1c5b4e853?w=800&auto=format&fit=crop',
      'price': 55.0,
      'title': 'Cinematic Portrait',
      'category': 'Portrait'
    },
    {
      'id': 'm6',
      'photographerName': 'Rahul P.',
      'imageUrl': 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=800&auto=format&fit=crop',
      'price': 89.0,
      'title': 'Product Focus',
      'category': 'Product'
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = Theme.of(context).colorScheme.onSurface;
    final bg = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                children: [
                  Text('MARKETPLACE',
                      style: GoogleFonts.spaceGrotesk(
                          fontSize: 24, fontWeight: FontWeight.w900,
                          letterSpacing: 4, color: fg)),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: fg),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            
            // Subtitle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                children: [
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFFFD600), shape: BoxShape.circle)),
                  const SizedBox(width: 10),
                  Text('CURATED BY AI PIXELS', style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.w700, color: fg.withOpacity(0.5), letterSpacing: 2)),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Grid
            Expanded(
              child: ValueListenableBuilder<List<Map<String, dynamic>>>(
                valueListenable: AppSession.instance.marketItemsNotifier,
                builder: (context, dynamicItems, _) {
                  final allItems = [..._stockItems, ...dynamicItems];
                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.72,
                    ),
                    itemCount: allItems.length,
                    itemBuilder: (context, index) {
                      return _MarketItemCard(item: allItems[index]);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MarketItemCard extends StatelessWidget {
  final Map<String, dynamic> item;
  const _MarketItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onSurface;
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final price = item['price'] ?? 0.0;
    final title = item['title'] ?? 'Untitled';
    final photo = item['photographerName'] ?? 'Unknown';
    final url = item['imageUrl'] ?? '';

    return Container(
      decoration: BoxDecoration(
        color: fg.withOpacity(0.03),
        border: Border.all(color: fg.withOpacity(0.1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image with overlay
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(url, fit: BoxFit.cover, 
                  errorBuilder: (_,__,___) => Container(color: fg.withOpacity(0.05), child: Icon(Icons.image_not_supported, color: fg.withOpacity(0.1)))),
                
                // DeviantArt Style Price Tag
                Positioned(
                  bottom: 12, left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text('₹${(price * 80).toInt()}', 
                      style: GoogleFonts.spaceGrotesk(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
          ),
          
          // Info & Buy
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.spaceGrotesk(fontSize: 11, fontWeight: FontWeight.w800, color: fg, letterSpacing: 1)),
                const SizedBox(height: 2),
                Text('CREATOR: $photo', maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(fontSize: 9, color: fg.withOpacity(0.5))),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: fg,
                      foregroundColor: bg,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                    ),
                    onPressed: () {
                      HapticFeedback.heavyImpact();
                      final s = AppSession.instance;
                      s.purchasedItemsNotifier.value = [...s.purchasedItemsNotifier.value, item];
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('PURCHASED: $title', style: GoogleFonts.spaceGrotesk(color: bg)),
                        backgroundColor: fg,
                      ));
                    },
                    child: Text('COLLECT NOW', style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
