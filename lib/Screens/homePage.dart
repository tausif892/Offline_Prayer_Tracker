import 'package:flutter/material.dart';
import 'package:timer/Calculation/schedular.dart';
import 'dart:math' as math;

// ============================================================
// Islamic-inspired colour palette & design tokens
// ============================================================
class IslamicTheme {
  static const Color darkGreen = Color(0xFF0D3B2E);
  static const Color deepGreen = Color(0xFF1B5E3B);
  static const Color midGreen = Color(0xFF2E7D52);
  static const Color gold = Color(0xFFD4A843);
  static const Color lightGold = Color(0xFFF0C96B);
  static const Color cream = Color(0xFFFAF3E0);
  static const Color surface = Color(0xFF122D23);
  static const Color cardBg = Color(0xFF1A3D2E);
  static const Color textLight = Color(0xFFF5ECD7);
  static const Color textMuted = Color(0xFFB8A88A);

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [darkGreen, Color(0xFF0A2A1F), Color(0xFF0C1F17)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cardBg, Color(0xFF142E22)],
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFD4A843), Color(0xFFF0C96B), Color(0xFFD4A843)],
  );
}

// ============================================================
// Prayer icon / colour map
// ============================================================
Map<String, Map<String, dynamic>> prayerMeta = {
  "Fajr": {"icon": Icons.brightness_3, "label": "الفجر", "color": const Color(0xFF7986CB)},
  "Sunrise": {"icon": Icons.wb_sunny_outlined, "label": "الشروق", "color": const Color(0xFFFF8F00)},
  "Dhuhr": {"icon": Icons.wb_sunny, "label": "الظهر", "color": const Color(0xFFFDD835)},
  "Asr": {"icon": Icons.wb_cloudy_outlined, "label": "العصر", "color": const Color(0xFF66BB6A)},
  "Sunset": {"icon": Icons.wb_twilight, "label": "الغروب", "color": const Color(0xFFFF7043)},
  "Maghrib": {"icon": Icons.nightlight_round, "label": "المغرب", "color": const Color(0xFFEF5350)},
  "Isha": {"icon": Icons.nights_stay, "label": "العشاء", "color": const Color(0xFF5C6BC0)},
};

// ============================================================
// HomePage
// ============================================================
class HomePage extends StatefulWidget {
  HomePage({super.key});

  final Schedular s = Schedular();

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  String selectedMethod = "Karachi";
  Map<String, dynamic>? dataMWL;
  Map<String, dynamic>? dataKarachi;
  bool _loading = true;

  late AnimationController _fadeController;
  late AnimationController _shimmerController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);

    _loadData();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  void _loadData() async {
    setState(() => _loading = true);
    final resultMWL = await widget.s.prayerSchedulerMWL();
    final resultK = await widget.s.prayerSchedulerKarachi();
    setState(() {
      dataMWL = resultMWL;
      dataKarachi = resultK;
      _loading = false;
    });
    _fadeController.forward(from: 0);
  }

  Map<String, dynamic> get _displayData =>
      selectedMethod == "MWL" ? dataMWL! : dataKarachi!;

  // ── helpers ──────────────────────────────────────────────
  String _formatTime(dynamic value) {
    if (value is DateTime) {
      final local = value.toLocal();
      final h = local.hour;
      final m = local.minute.toString().padLeft(2, '0');
      final period = h >= 12 ? 'PM' : 'AM';
      final h12 = h % 12 == 0 ? 12 : h % 12;
      return "$h12:$m $period";
    }
    return value.toString();
  }

  String _todayDate() {
    final now = DateTime.now();
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return "${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}";
  }

  // ── build ─────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: IslamicTheme.darkGreen,
      body: Container(
        decoration: const BoxDecoration(gradient: IslamicTheme.backgroundGradient),
        child: SafeArea(
          child: _loading ? _buildLoader() : _buildContent(),
        ),
      ),
    );
  }

  // ── loading screen ────────────────────────────────────────
  Widget _buildLoader() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _GoldenCrescent(shimmer: _shimmerController),
          const SizedBox(height: 24),
          const Text(
            'بِسْمِ اللَّهِ',
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 28,
              color: IslamicTheme.gold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Calculating prayer times…',
            style: TextStyle(color: IslamicTheme.textMuted, fontSize: 14),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 180,
            child: LinearProgressIndicator(
              backgroundColor: IslamicTheme.surface,
              valueColor: const AlwaysStoppedAnimation<Color>(IslamicTheme.gold),
              minHeight: 2,
            ),
          ),
        ],
      ),
    );
  }

  // ── main content ──────────────────────────────────────────
  Widget _buildContent() {
    return FadeTransition(
      opacity: _fadeAnim,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverToBoxAdapter(child: _buildMethodSelector()),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final entries = _displayData.entries.toList();
                  return _PrayerCard(
                    name: entries[index].key,
                    time: _formatTime(entries[index].value),
                    meta: prayerMeta[entries[index].key] ??
                        {"icon": Icons.access_time, "label": entries[index].key, "color": IslamicTheme.gold},
                    delay: Duration(milliseconds: 60 * index),
                  );
                },
                childCount: _displayData.entries.length,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  // ── header ────────────────────────────────────────────────
  Widget _buildHeader() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Geometric pattern background
        Positioned.fill(
          child: CustomPaint(painter: _GeometricPainter()),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            children: [
              _GoldenCrescent(shimmer: _shimmerController),
              const SizedBox(height: 16),
              ShaderMask(
                shaderCallback: (b) => IslamicTheme.goldGradient.createShader(b),
                child: const Text(
                  'مواقيت الصلاة',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 3,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Prayer Times',
                style: TextStyle(
                  fontSize: 16,
                  color: IslamicTheme.textMuted,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                height: 1,
                width: 120,
                decoration: const BoxDecoration(
                  gradient: IslamicTheme.goldGradient,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _todayDate(),
                style: const TextStyle(color: IslamicTheme.textMuted, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── method selector ───────────────────────────────────────
  Widget _buildMethodSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: IslamicTheme.cardGradient,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: IslamicTheme.gold.withValues(alpha: 0.3), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 3,
                  height: 18,
                  decoration: BoxDecoration(
                    gradient: IslamicTheme.goldGradient,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Calculation Method',
                  style: TextStyle(
                    color: IslamicTheme.gold,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: IslamicTheme.darkGreen.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: IslamicTheme.gold.withValues(alpha: 0.25)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedMethod,
                  isExpanded: true,
                  dropdownColor: IslamicTheme.surface,
                  icon: const Icon(Icons.keyboard_arrow_down, color: IslamicTheme.gold),
                  style: const TextStyle(color: IslamicTheme.textLight, fontSize: 14),
                  onChanged: (value) {
                    setState(() => selectedMethod = value!);
                    _fadeController.forward(from: 0);
                  },
                  items: const [
                    DropdownMenuItem(
                      value: "MWL",
                      child: _MethodItem(
                        title: "Muslim World League",
                        subtitle: "Fajr 18°  ·  Isha 17°",
                        flag: "🌍",
                      ),
                    ),
                    DropdownMenuItem(
                      value: "Karachi",
                      child: _MethodItem(
                        title: "University of Islamic Sciences",
                        subtitle: "Karachi  ·  Fajr & Isha 18°",
                        flag: "🕌",
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// Prayer Card
// ============================================================
class _PrayerCard extends StatefulWidget {
  final String name;
  final String time;
  final Map<String, dynamic> meta;
  final Duration delay;

  const _PrayerCard({
    required this.name,
    required this.time,
    required this.meta,
    required this.delay,
  });

  @override
  State<_PrayerCard> createState() => _PrayerCardState();
}

class _PrayerCardState extends State<_PrayerCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _scale = Tween<double>(begin: 0.85, end: 1).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack),
    );
    _slide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
    Future.delayed(widget.delay, () {
      if (mounted) {
        _ctrl.forward();
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color accentColor = widget.meta['color'] as Color;
    final IconData icon = widget.meta['icon'] as IconData;
    final String arabicLabel = widget.meta['label'] as String;

    return ScaleTransition(
      scale: _scale,
      child: SlideTransition(
        position: _slide,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            gradient: IslamicTheme.cardGradient,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.25),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Row(
              children: [
                // Left accent bar
                Container(
                  width: 4,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [accentColor, accentColor.withValues(alpha: 0.3)],
                    ),
                  ),
                ),
                // Icon bubble
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                      border: Border.all(color: accentColor.withValues(alpha: 0.3)),
                    ),
                    child: Icon(icon, color: accentColor, size: 22),
                  ),
                ),
                // Prayer name
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.name,
                        style: const TextStyle(
                          color: IslamicTheme.textLight,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        arabicLabel,
                        style: TextStyle(
                          color: accentColor.withValues(alpha: 0.8),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                // Time
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border:
                          Border.all(color: accentColor.withValues(alpha: 0.2)),
                    ),
                    child: Text(
                      widget.time,
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// Method dropdown item
// ============================================================
class _MethodItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final String flag;

  const _MethodItem({
    required this.title,
    required this.subtitle,
    required this.flag,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(flag, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title,
                style: const TextStyle(
                    color: IslamicTheme.textLight,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            Text(subtitle,
                style: const TextStyle(
                    color: IslamicTheme.textMuted, fontSize: 11)),
          ],
        ),
      ],
    );
  }
}

// ============================================================
// Crescent moon + star widget (pure code, no assets needed)
// ============================================================
class _GoldenCrescent extends StatelessWidget {
  final AnimationController shimmer;

  const _GoldenCrescent({required this.shimmer});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: shimmer,
      builder: (_, child) => CustomPaint(
        size: const Size(72, 72),
        painter: _CrescentPainter(shimmer.value),
      ),
    );
  }
}

class _CrescentPainter extends CustomPainter {
  final double t;
  _CrescentPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.42;

    final shimmedGold = Color.lerp(IslamicTheme.gold, IslamicTheme.lightGold, t)!;
    final paint = Paint()..color = shimmedGold;

    // Draw crescent: big circle minus smaller offset circle
    final path = Path()
      ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));

    final cutPath = Path()
      ..addOval(Rect.fromCircle(
          center: Offset(cx + r * 0.35, cy - r * 0.05), radius: r * 0.76));

    canvas.drawPath(
      Path.combine(PathOperation.difference, path, cutPath),
      paint,
    );

    // Draw star
    _drawStar(canvas, Offset(cx + r * 0.72, cy - r * 0.48), r * 0.2, 5, paint);
  }

  void _drawStar(Canvas canvas, Offset center, double outerR, int points, Paint paint) {
    final innerR = outerR * 0.42;
    final path = Path();
    for (int i = 0; i < points * 2; i++) {
      final angle = (math.pi / points) * i - math.pi / 2;
      final rad = i.isEven ? outerR : innerR;
      final x = center.dx + rad * math.cos(angle);
      final y = center.dy + rad * math.sin(angle);
      if (i == 0) { path.moveTo(x, y); } else { path.lineTo(x, y); }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CrescentPainter old) => old.t != t;
}

// ============================================================
// Geometric Islamic background pattern painter
// ============================================================
class _GeometricPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = IslamicTheme.gold.withValues(alpha: 0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const step = 40.0;
    for (double x = 0; x < size.width + step; x += step) {
      for (double y = 0; y < size.height + step; y += step) {
        _drawEightPointStar(canvas, Offset(x, y), 14, paint);
      }
    }
  }

  void _drawEightPointStar(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final a1 = (math.pi / 4) * i - math.pi / 2;
      final a2 = a1 + math.pi / 8;
      final x1 = center.dx + r * math.cos(a1);
      final y1 = center.dy + r * math.sin(a1);
      final x2 = center.dx + r * 0.45 * math.cos(a2);
      final y2 = center.dy + r * 0.45 * math.sin(a2);
      if (i == 0) { path.moveTo(x1, y1); } else { path.lineTo(x1, y1); }
      path.lineTo(x2, y2);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_GeometricPainter old) => false;
}
