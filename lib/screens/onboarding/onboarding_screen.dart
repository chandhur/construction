import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../core/theme/app_theme.dart';
import '../../data/dummy_data.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage < 2) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  void _skip() => Navigator.pushReplacementNamed(context, '/login');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemCount: DummyData.onboardingData.length,
            itemBuilder: (context, index) {
              final data = DummyData.onboardingData[index];
              return _OnboardingPage(data: data, index: index);
            },
          ),
          // Top skip button
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            right: 20,
            child: AnimatedOpacity(
              opacity: _currentPage < 2 ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: GestureDetector(
                onTap: _skip,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.textPrimary.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Skip',
                    style: GoogleFonts.poppins(
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Bottom controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildBottomControls(),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    final data = DummyData.onboardingData[_currentPage];
    final Color activeColor =
        (data['gradientStart'] as Color?) ?? AppTheme.primary;
    final isLast = _currentPage == 2;

    return Container(
      padding: EdgeInsets.fromLTRB(
          32, 24, 32, MediaQuery.of(context).padding.bottom + 40),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Page indicator
          SmoothPageIndicator(
            controller: _controller,
            count: DummyData.onboardingData.length,
            effect: ExpandingDotsEffect(
              dotHeight: 8,
              dotWidth: 8,
              expansionFactor: 4,
              activeDotColor: activeColor,
              dotColor: AppTheme.divider,
              spacing: 6,
            ),
          ),

          // CTA button
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            width: isLast ? 160 : 60,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  data['gradientStart'] as Color? ?? AppTheme.primary,
                  data['gradientEnd'] as Color? ?? AppTheme.primaryDark,
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: activeColor.withValues(alpha: 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _next,
                borderRadius: BorderRadius.circular(28),
                child: Center(
                  child: isLast
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Get Started',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded,
                                color: Colors.white, size: 20),
                          ],
                        )
                      : const Icon(Icons.arrow_forward_rounded,
                          color: Colors.white, size: 24),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final Map<String, dynamic> data;
  final int index;

  const _OnboardingPage({required this.data, required this.index});

  @override
  Widget build(BuildContext context) {
    final Color gradStart = data['gradientStart'] as Color;
    final Color gradEnd = data['gradientEnd'] as Color;
    final Color bgStart = data['bgGradStart'] as Color;

    return Container(
      color: bgStart,
      child: Column(
        children: [
          // Illustration area
          Expanded(
            flex: 55,
            child: _buildIllustration(gradStart, gradEnd),
          ),
          // Text area
          Expanded(
            flex: 35,
            child: _buildTextContent(gradStart),
          ),
          // Reserve space for the floating bottom controls bar
          const SizedBox(height: 108),
        ],
      ),
    );
  }

  Widget _buildIllustration(Color gradStart, Color gradEnd) {
    return ClipRect(
      child: Stack(
      fit: StackFit.expand,
      children: [
        // Gradient background shape
        Positioned(
          top: -40,
          left: -40,
          right: -40,
          child: Container(
            height: 380,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  gradStart.withValues(alpha: 0.15),
                  Colors.transparent,
                ],
                radius: 0.8,
              ),
            ),
          ),
        ),

        // Main 3D card illustration
        Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 60),
            child: Transform(
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateX(-0.05)
                ..rotateY(0.05),
              alignment: Alignment.center,
              child: Container(
                width: 280,
                height: 260,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [gradStart, gradEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: gradStart.withValues(alpha: 0.4),
                      blurRadius: 40,
                      offset: const Offset(0, 20),
                      spreadRadius: -5,
                    ),
                    BoxShadow(
                      color: gradStart.withValues(alpha: 0.15),
                      blurRadius: 80,
                      offset: const Offset(0, 40),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Grid pattern overlay
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _GridPainter(),
                      ),
                    ),
                    // Icon and stats
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              data['icon'] as IconData,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            data['highlight'] as String,
                            style: GoogleFonts.poppins(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Excellence\nRedefined',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              _StatChip(
                                value: data['stat1'] as String,
                                label: data['stat1Label'] as String,
                              ),
                              const SizedBox(width: 12),
                              _StatChip(
                                value: data['stat2'] as String,
                                label: data['stat2Label'] as String,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
                .animate()
                .fadeIn(
                    delay: Duration(milliseconds: 200 + index * 100),
                    duration: 600.ms)
                .slideY(
                    begin: 0.3,
                    end: 0,
                    delay: Duration(milliseconds: 200 + index * 100),
                    curve: Curves.easeOut),
          ),
        ),

        // Floating mini cards
        ..._buildFloatingCards(gradStart),
      ],
    ),
    );
  }

  List<Widget> _buildFloatingCards(Color color) {
    return [
      // Rating card — top-right, inset enough to avoid clipping
      Positioned(
        top: 54,
        right: 20,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 120),
          child: _FloatingCard(
            color: color,
            icon: Icons.star_rounded,
            label: '4.9★',
            subtitle: 'Rating',
          ).animate().fadeIn(delay: 600.ms).slideX(begin: 0.2, end: 0),
        ),
      ),
      // Certified card — bottom-left
      Positioned(
        bottom: 110,
        left: 20,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 120),
          child: _FloatingCard(
            color: color,
            icon: Icons.verified_rounded,
            label: 'ISO',
            subtitle: 'Certified',
          ).animate().fadeIn(delay: 800.ms).slideX(begin: -0.2, end: 0),
        ),
      ),
    ];
  }

  Widget _buildTextContent(Color activeColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: activeColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              data['highlight'] as String,
              style: GoogleFonts.poppins(
                color: activeColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            data['title'] as String,
            style: GoogleFonts.poppins(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            data['subtitle'] as String,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppTheme.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      )
          .animate()
          .fadeIn(
              delay: Duration(milliseconds: 300 + index * 100),
              duration: 600.ms)
          .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String value;
  final String label;

  const _StatChip({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 10,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingCard extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String label;
  final String subtitle;

  const _FloatingCard({
    required this.color,
    required this.icon,
    required this.label,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 14),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary),
              ),
              Text(
                subtitle,
                style: GoogleFonts.poppins(
                    fontSize: 10, color: AppTheme.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 0.8;

    const step = 30.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => false;
}
