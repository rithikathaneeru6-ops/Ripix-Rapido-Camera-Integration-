import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/app_session.dart';
import '../utils/app_navigator.dart';

class WorkshopScreen extends StatefulWidget {
  const WorkshopScreen({super.key});

  @override
  State<WorkshopScreen> createState() => _WorkshopScreenState();
}

class _WorkshopScreenState extends State<WorkshopScreen> with SingleTickerProviderStateMixin {
  final _urlCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  bool _isPublishing = false;
  late TabController _tabCtrl;

  final List<String> _locationSuggestions = [
    'Bandra, Mumbai',
    'Colaba, Mumbai',
    'Hauz Khas, Delhi',
    'Indiranagar, Bangalore',
    'Jubilee Hills, Hyderabad',
    'Marine Drive, Mumbai',
    'Park Street, Kolkata',
    'Andheri West, Mumbai',
    'Whitefield, Bangalore',
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _priceCtrl.dispose();
    _titleCtrl.dispose();
    _locationCtrl.dispose();
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    if (_urlCtrl.text.isEmpty || _priceCtrl.text.isEmpty || _titleCtrl.text.isEmpty) {
      HapticFeedback.vibrate();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text('All fields are required for a premium listing'),
        ),
      );
      return;
    }

    setState(() => _isPublishing = true);
    HapticFeedback.mediumImpact();
    
    // Aesthetic delay
    await Future.delayed(const Duration(milliseconds: 1200));

    final price = double.tryParse(_priceCtrl.text) ?? 499.0;
    final session = AppSession.instance;
    
    final newItem = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'title': _titleCtrl.text.trim(),
      'photographerName': session.name.isEmpty ? 'Pro Creator' : session.name,
      'imageUrl': _urlCtrl.text.trim(),
      'price': price,
      'location': _locationCtrl.text.trim().isEmpty ? 'Unknown Studio' : _locationCtrl.text.trim(),
      'timestamp': DateTime.now().toIso8601String(),
    };

    final currentMarket = List<Map<String, dynamic>>.from(session.marketItemsNotifier.value);
    currentMarket.insert(0, newItem);
    session.marketItemsNotifier.value = currentMarket;
    await session.saveMarketItems(); // Force persistence

    if (mounted) {
      setState(() => _isPublishing = false);
      _urlCtrl.clear();
      _priceCtrl.clear();
      _titleCtrl.clear();
      _locationCtrl.clear();
      
      HapticFeedback.heavyImpact();
      _tabCtrl.animateTo(1); // Move to Vault
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.black,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          content: Row(
            children: [
              const Icon(Icons.verified, color: Color(0xFFFFD600), size: 18),
              const SizedBox(width: 12),
              Text('ASSET PUBLISHED TO GLOBAL WORKSHOP', 
                style: GoogleFonts.spaceGrotesk(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1)),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final fg = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      backgroundColor: bg,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            stretch: true,
            backgroundColor: bg,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded, color: fg, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: false,
              titlePadding: const EdgeInsets.only(left: 24, bottom: 60),
              title: Text('WORKSHOP', 
                style: GoogleFonts.playfairDisplay(
                  color: fg, 
                  fontWeight: FontWeight.w900, 
                  fontSize: 28,
                  letterSpacing: 1,
                )),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [fg.withOpacity(0.05), bg],
                      ),
                    ),
                  ),
                  Positioned(
                    right: -20, top: 40,
                    child: Opacity(
                      opacity: 0.03,
                      child: Icon(Icons.camera_rounded, size: 200, color: fg),
                    ),
                  ),
                ],
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                alignment: Alignment.centerLeft,
                child: TabBar(
                  controller: _tabCtrl,
                  isScrollable: true,
                  labelColor: fg,
                  unselectedLabelColor: fg.withOpacity(0.3),
                  indicatorColor: fg,
                  indicatorSize: TabBarIndicatorSize.label,
                  padding: EdgeInsets.zero,
                  labelStyle: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 2),
                  unselectedLabelStyle: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w700, fontSize: 12),
                  tabs: const [
                    Tab(text: 'NEW LISTING'),
                    Tab(text: 'MY VAULT'),
                  ],
                ),
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _buildUploadForm(fg, bg),
            _buildVaultContent(fg, bg),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadForm(Color fg, Color bg) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InputField(
            controller: _titleCtrl,
            label: 'TITLE',
            hint: 'e.g. Urban Serenity #04',
            icon: Icons.title_rounded,
          ),
          const SizedBox(height: 24),
          _InputField(
            controller: _urlCtrl,
            label: 'IMAGE URL',
            hint: 'https://images.unsplash.com/...',
            icon: Icons.link_rounded,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: _InputField(
                  controller: _priceCtrl,
                  label: 'PRICE',
                  hint: '₹ 499',
                  icon: Icons.currency_rupee_rounded,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 3,
                child: Autocomplete<String>(
                  optionsBuilder: (value) {
                    if (value.text.isEmpty) return const Iterable<String>.empty();
                    return _locationSuggestions.where((loc) => 
                      loc.toLowerCase().contains(value.text.toLowerCase()));
                  },
                  onSelected: (selection) => _locationCtrl.text = selection,
                  fieldViewBuilder: (ctx, ctrl, fNode, onSub) {
                    return _InputField(
                      controller: ctrl,
                      focusNode: fNode,
                      label: 'LOCATION',
                      hint: 'Mumbai, India',
                      icon: Icons.location_on_outlined,
                      onChanged: (v) => _locationCtrl.text = v,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            height: 64,
            child: ElevatedButton(
              onPressed: _isPublishing ? null : _publish,
              style: ElevatedButton.styleFrom(
                backgroundColor: fg,
                foregroundColor: bg,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                elevation: 12,
                shadowColor: fg.withOpacity(0.3),
              ),
              child: _isPublishing 
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.publish_rounded, size: 20),
                      const SizedBox(width: 12),
                      Text('PUBLISH PREMIUM ASSET', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w900, letterSpacing: 2)),
                    ],
                  ),
            ),
          ),
          const SizedBox(height: 40),
          _buildPremiumDisclaimer(fg),
        ],
      ),
    );
  }

  Widget _buildVaultContent(Color fg, Color bg) {
    return ValueListenableBuilder(
      valueListenable: AppSession.instance.marketItemsNotifier,
      builder: (context, List<Map<String, dynamic>> items, _) {
        return CustomScrollView(
          slivers: [
            if (items.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.auto_awesome_mosaic_outlined, size: 48, color: fg.withOpacity(0.1)),
                      const SizedBox(height: 16),
                      Text('YOUR VAULT IS EMPTY', 
                        style: GoogleFonts.spaceGrotesk(fontSize: 12, fontWeight: FontWeight.w800, color: fg.withOpacity(0.4), letterSpacing: 3)),
                    ],
                  ),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                sliver: SliverToBoxAdapter(
                  child: Text('RECENT CAPTURES', 
                    style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 4, color: fg.withOpacity(0.5))),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 24,
                    childAspectRatio: 0.7,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _CaptureCard(item: items[index]),
                    childCount: items.length,
                  ),
                ),
              ),
            ],
            
            // Fixed Curator Section
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CURATED BY SYSTEM', 
                      style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 4, color: fg.withOpacity(0.5))),
                    const SizedBox(height: 24),
                    _buildCuratedGrid(fg),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 48)),
          ],
        );
      },
    );
  }

  Widget _buildCuratedGrid(Color fg) {
    const curated = [
      {'title': 'STREET VIBE', 'asset': 'assets/images/kitten_street.png', 'price': '₹499'},
      {'title': 'PORTRAIT MODE', 'asset': 'assets/images/kitten_portrait.png', 'price': '₹799'},
      {'title': 'GOLDEN HOUR', 'asset': 'assets/images/kitten_golden.png', 'price': '₹299'},
      {'title': 'URBAN EXPLORE', 'asset': 'assets/images/kitten_urban.png', 'price': '₹899'},
    ];
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: curated.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 24,
        childAspectRatio: 0.75,
      ),
      itemBuilder: (context, index) {
        final item = curated[index];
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
                      image: DecorationImage(
                        image: AssetImage(item['asset']!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(item['title']!, 
              style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2, color: fg)),
          ],
        );
      },
    );
  }

  Widget _buildPremiumDisclaimer(Color fg) {
    return Container(
      padding: const EdgeInsets.all(20),
      color: fg.withOpacity(0.03),
      child: Row(
        children: [
          Icon(Icons.stars_rounded, color: fg.withOpacity(0.4), size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'All assets published are subject to premium curation and AI verification for maximum quality and copyright protection.',
              style: GoogleFonts.inter(fontSize: 11, height: 1.5, color: fg.withOpacity(0.4), fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType keyboardType;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;

  const _InputField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.focusNode,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onSurface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.spaceGrotesk(fontSize: 10, fontWeight: FontWeight.w800, color: fg.withOpacity(0.5), letterSpacing: 2.5)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          keyboardType: keyboardType,
          style: GoogleFonts.spaceGrotesk(color: fg, fontSize: 14, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.inter(color: fg.withOpacity(0.2), fontSize: 13),
            prefixIcon: Icon(icon, size: 20, color: fg.withOpacity(0.4)),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: fg.withOpacity(0.1))),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: fg, width: 2)),
            contentPadding: const EdgeInsets.symmetric(vertical: 18),
          ),
        ),
      ],
    );
  }
}

class _CaptureCard extends StatelessWidget {
  final Map<String, dynamic> item;

  const _CaptureCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onSurface;
    final bg = Theme.of(context).scaffoldBackgroundColor;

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
                    BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: ClipRRect(
                  child: Image.network(
                    item['imageUrl'] ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => 
                      Center(child: Icon(Icons.broken_image_outlined, color: fg.withOpacity(0.1))),
                  ),
                ),
              ),
                ],
              ),
            ),
        const SizedBox(height: 12),
        Text(item['title'] ?? 'UNTITLED', 
          style: GoogleFonts.spaceGrotesk(fontSize: 11, fontWeight: FontWeight.w800, color: fg, letterSpacing: 1),
          maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 2),
        Row(
          children: [
            Icon(Icons.location_on, size: 8, color: fg.withOpacity(0.3)),
            const SizedBox(width: 4),
            Expanded(
              child: Text(item['location'] ?? 'STUDIO', 
                style: GoogleFonts.inter(fontSize: 9, color: fg.withOpacity(0.4), fontWeight: FontWeight.w600, letterSpacing: 0.5),
                maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ],
    );
  }
}
