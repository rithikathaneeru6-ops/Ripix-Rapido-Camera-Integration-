import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// ─────────────────────────────────────────────────────────────────
// Support Chat Screen — premium customer care
// ─────────────────────────────────────────────────────────────────
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});
  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen>
    with SingleTickerProviderStateMixin {
  final _msgCtrl    = TextEditingController();
  final _scroll     = ScrollController();
  final _msgs       = <_Msg>[];
  bool  _botTyping  = false;

  late final AnimationController _fadeCtrl;
  late final Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500))..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    // Welcome message from bot
    _msgs.add(_Msg(
      text: "👋  Hi! I'm Ripix Support. How can I help you today?\n\nYou can ask me about bookings, payments, photos, cancellations, or anything else.",
      isUser: false,
      time: DateTime.now(),
    ));
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scroll.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  void _send() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    HapticFeedback.lightImpact();
    setState(() {
      _msgs.add(_Msg(text: text, isUser: true, time: DateTime.now()));
      _botTyping = true;
    });
    _msgCtrl.clear();
    _scrollToBottom();

    // Simulate typing delay then bot responds
    final delay = 800 + (text.length * 15).clamp(0, 1200);
    Future.delayed(Duration(milliseconds: delay), () {
      if (!mounted) return;
      setState(() {
        _botTyping = false;
        _msgs.add(_Msg(
          text: _botReply(text),
          isUser: false,
          time: DateTime.now(),
        ));
      });
      _scrollToBottom(delayed: true);
    });
  }

  void _scrollToBottom({bool delayed = false}) {
    Future.delayed(Duration(milliseconds: delayed ? 120 : 40), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _botReply(String input) {
    final q = input.toLowerCase();
    if (q.contains('cancel')) {
      return 'Sessions can be cancelled up to 2 hours before the shoot at no charge. Same-day cancellations incur a 10% convenience fee. To cancel, go to Sessions → tap your booking → Cancel.';
    }
    if (q.contains('refund')) {
      return 'Refunds are processed within 5–7 business days to your original payment method. If you haven\'t received yours, write to refunds@ripix.in with your booking ID.';
    }
    if (q.contains('photo') || q.contains('image') || q.contains('picture')) {
      return 'Your photos are delivered within 48 hours of the shoot as high-resolution JPEGs via a private gallery link sent to your registered email.';
    }
    if (q.contains('price') || q.contains('cost') || q.contains('fee') || q.contains('rate')) {
      return 'Pricing starts from ₹1,499 for a 30-min personal shoot. Pricing is shown dynamically when you select your shoot type and location. No hidden charges.';
    }
    if (q.contains('pay') || q.contains('upi') || q.contains('card')) {
      return 'We accept UPI, all major credit/debit cards, and net banking. Payment is collected only after you confirm a photographer — never upfront.';
    }
    if (q.contains('book') || q.contains('shoot') || q.contains('session')) {
      return 'To book: tap "Start Shoot" on the home screen → select shoot type & duration → pick a nearby photographer → confirm. It takes under 2 minutes! 📸';
    }
    if (q.contains('photographer') || q.contains('creator')) {
      return 'All Ripix photographers are verified professionals. You can view their portfolio, ratings, and response time before confirming a session.';
    }
    if (q.contains('account') || q.contains('profile') || q.contains('login')) {
      return 'For account issues, tap the Profile icon on the home screen. If you\'re locked out, write to support@ripix.in with your registered email. Our team responds within 24 hours.';
    }
    if (q.contains('hello') || q.contains('hi') || q.contains('hey')) {
      return 'Hello! 👋  Happy to help. Could you share more details about what you need assistance with — bookings, payments, photos, or something else?';
    }
    if (q.contains('thank')) {
      return 'You\'re very welcome! Is there anything else I can help you with? 😊';
    }
    return 'Thanks for reaching out! Our support team has received your message and will respond within 24 hours.\n\nFor urgent queries, email us at: support@ripix.in\nOr call: +91 98765 43210 (Mon–Sat, 9 AM – 8 PM IST)';
  }

  // ── Quick prompts ──────────────────────────────────────────────
  static const _quickPrompts = [
    'How do I cancel?',
    'When do I get my photos?',
    'Pricing details',
    'Payment options',
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg   = Theme.of(context).scaffoldBackgroundColor;
    final fg   = Theme.of(context).colorScheme.onSurface;
    final sub  = isDark ? Colors.white54  : Colors.black45;
    final surf = isDark ? const Color(0xFF1C1C1C) : const Color(0xFFF4F4F4);

    return Scaffold(
      backgroundColor: bg,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Column(
          children: [

            // ── Premium header with glass blur ───────────────────
            ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  color: bg.withValues(alpha: 0.85),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                      child: Row(
                        children: [
                          // Glass back button
                          _GlassBack(),
                          const SizedBox(width: 16),
                          // Support avatar
                          Container(
                            width: 40, height: 40,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFD600),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.support_agent_rounded,
                                size: 22, color: Color(0xFF0A0A0A)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Ripix Support',
                                    style: GoogleFonts.playfairDisplay(
                                        fontSize: 16, fontWeight: FontWeight.w700,
                                        color: fg)),
                                Row(
                                  children: [
                                    Container(
                                      width: 7, height: 7,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF22C55E),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text('Online · Typically replies instantly',
                                        style: GoogleFonts.inter(
                                            fontSize: 11, color: sub)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Phone icon
                          GestureDetector(
                            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: const Color(0xFF0A0A0A),
                                behavior: SnackBarBehavior.floating,
                                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                                content: Text('+91 98765 43210  (Mon–Sat 9 AM–8 PM)',
                                    style: GoogleFonts.inter(color: Colors.white, fontSize: 12)),
                              ),
                            ),
                            child: Container(
                              width: 36, height: 36,
                              decoration: BoxDecoration(
                                color: fg.withValues(alpha: 0.07),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.call_outlined, size: 18, color: fg),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Divider
            Container(height: 1, color: fg.withValues(alpha: 0.08)),

            // ── Quick prompts ─────────────────────────────────────
            if (_msgs.length <= 1)
              Container(
                color: bg,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _quickPrompts.map((p) => GestureDetector(
                      onTap: () { _msgCtrl.text = p; _send(); },
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: fg.withValues(alpha: 0.2), width: 1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(p,
                            style: GoogleFonts.inter(
                                fontSize: 12, color: fg, fontWeight: FontWeight.w500)),
                      ),
                    )).toList(),
                  ),
                ),
              ),

            // ── Messages list ─────────────────────────────────────
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                physics: const BouncingScrollPhysics(),
                itemCount: _msgs.length + (_botTyping ? 1 : 0),
                itemBuilder: (_, i) {
                  if (_botTyping && i == _msgs.length) {
                    return _TypingBubble(surf: surf, fg: fg);
                  }
                  final msg = _msgs[i];
                  return _MsgBubble(msg: msg, surf: surf, fg: fg, sub: sub);
                },
              ),
            ),

            // ── Frosted glass input bar ───────────────────────────
            ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  color: bg.withValues(alpha: 0.90),
                  child: Column(
                    children: [
                      Container(height: 1, color: fg.withValues(alpha: 0.08)),
                      SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: surf,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                        color: fg.withValues(alpha: 0.10), width: 1),
                                  ),
                                  child: TextField(
                                    controller: _msgCtrl,
                                    style: GoogleFonts.inter(fontSize: 14, color: fg),
                                    onSubmitted: (_) => _send(),
                                    textInputAction: TextInputAction.send,
                                    decoration: InputDecoration(
                                      hintText: 'Type your message…',
                                      hintStyle: GoogleFonts.inter(
                                          fontSize: 14, color: sub),
                                      border: InputBorder.none,
                                      contentPadding: const EdgeInsets.symmetric(
                                          horizontal: 18, vertical: 12),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              GestureDetector(
                                onTap: _send,
                                child: Container(
                                  width: 46, height: 46,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF0A0A0A),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.send_rounded,
                                      size: 20, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Message Bubble
// ─────────────────────────────────────────────────────────────────
class _MsgBubble extends StatelessWidget {
  final _Msg msg;
  final Color surf, fg, sub;
  const _MsgBubble({required this.msg, required this.surf, required this.fg, required this.sub});

  @override
  Widget build(BuildContext context) {
    final isUser = msg.isUser;
    final timeStr = '${msg.time.hour.toString().padLeft(2, '0')}:${msg.time.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              width: 28, height: 28,
              decoration: const BoxDecoration(
                color: Color(0xFFFFD600),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.support_agent_rounded,
                  size: 15, color: Color(0xFF0A0A0A)),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isUser ? const Color(0xFF0A0A0A) : surf,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isUser ? 18 : 4),
                      bottomRight: Radius.circular(isUser ? 4 : 18),
                    ),
                  ),
                  child: Text(
                    msg.text,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: isUser ? Colors.white : fg,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(timeStr,
                    style: GoogleFonts.inter(fontSize: 10, color: sub)),
              ],
            ),
          ),
          if (isUser) const SizedBox(width: 4),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Typing indicator
// ─────────────────────────────────────────────────────────────────
class _TypingBubble extends StatefulWidget {
  final Color surf, fg;
  const _TypingBubble({required this.surf, required this.fg});
  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 28, height: 28,
            decoration: const BoxDecoration(
                color: Color(0xFFFFD600), shape: BoxShape.circle),
            child: const Icon(Icons.support_agent_rounded,
                size: 15, color: Color(0xFF0A0A0A)),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: widget.surf,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18), topRight: Radius.circular(18),
                bottomLeft: Radius.circular(4), bottomRight: Radius.circular(18),
              ),
            ),
            child: AnimatedBuilder(
              animation: _anim,
              builder: (_, __) => Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (i) {
                  final delay = i * 0.2;
                  final opacity = ((_anim.value + delay) % 1.0).clamp(0.2, 1.0);
                  return Container(
                    margin: EdgeInsets.only(right: i < 2 ? 4 : 0),
                    width: 7, height: 7,
                    decoration: BoxDecoration(
                      color: widget.fg.withValues(alpha: opacity),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Glass back button — reusable
// ─────────────────────────────────────────────────────────────────
class _GlassBack extends StatelessWidget {
  const _GlassBack();

  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onSurface;
    return GestureDetector(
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
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Message model
// ─────────────────────────────────────────────────────────────────
class _Msg {
  final String text;
  final bool isUser;
  final DateTime time;
  const _Msg({required this.text, required this.isUser, required this.time});
}
