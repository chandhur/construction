import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/app_provider.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _landCtrl = TextEditingController();
  final _floorsCtrl = TextEditingController(text: '1');
  String _selectedPackage = 'Premium';
  int _floors = 1;

  final List<Map<String, dynamic>> _packages = [
    {
      'name': 'Basic',
      'rate': '₹1,500 – ₹2,000',
      'color': Color(0xFF34C759),
      'icon': Icons.home_outlined,
      'desc': 'Standard materials, functional design',
      'features': ['RCC Structure', 'Standard Tiles', 'Basic Kitchen', 'Paint Finish'],
    },
    {
      'name': 'Premium',
      'rate': '₹2,200 – ₹2,800',
      'color': Color(0xFF5B6EF5),
      'icon': Icons.home_rounded,
      'desc': 'Quality materials, elegant finishes',
      'features': ['Branded Fittings', 'Granite Flooring', 'Modular Kitchen', 'Texture Paint'],
    },
    {
      'name': 'Luxury',
      'rate': '₹3,500 – ₹4,500',
      'color': Color(0xFFFF6B35),
      'icon': Icons.villa_rounded,
      'desc': 'Premium imports, bespoke interiors',
      'features': ['Imported Marble', 'Smart Home', 'Italian Kitchen', 'Designer Lighting'],
    },
  ];

  @override
  void dispose() {
    _landCtrl.dispose();
    _floorsCtrl.dispose();
    super.dispose();
  }

  void _calculate() {
    final landSize = double.tryParse(_landCtrl.text);
    if (landSize == null || landSize <= 0) {
      _showError('Please enter a valid land size');
      return;
    }
    context.read<AppProvider>().calculateCost(
          landSize: landSize,
          floors: _floors,
          package: _selectedPackage,
        );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13)),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInputSection(),
                  const SizedBox(height: 28),
                  _buildFloorSelector(),
                  const SizedBox(height: 28),
                  _buildPackageSelector(),
                  const SizedBox(height: 32),
                  _buildEstimateButton(),
                  const SizedBox(height: 24),
                  Consumer<AppProvider>(
                    builder: (context, provider, _) {
                      if (!provider.showCalculatorResult) return const SizedBox();
                      return _buildResultCard(provider)
                          .animate()
                          .fadeIn(duration: 500.ms)
                          .slideY(begin: 0.3, end: 0, curve: Curves.easeOut);
                    },
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 140,
      pinned: true,
      backgroundColor: AppTheme.secondary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.secondary, Color(0xFF2D2D44)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.calculate_rounded,
                            color: AppTheme.primary, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Cost Estimator',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              )),
                          Text('Get an instant construction estimate',
                              style: GoogleFonts.poppins(
                                  color: Colors.white54, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
        title: Text('Cost Estimator',
            style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 18)),
      ),
      automaticallyImplyLeading: false,
    );
  }

  Widget _buildInputSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.straighten_rounded,
                  color: AppTheme.primary, size: 20),
              const SizedBox(width: 8),
              Text('Land Details',
                  style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _landCtrl,
            keyboardType: TextInputType.number,
            onChanged: (_) =>
                context.read<AppProvider>().resetCalculator(),
            decoration: InputDecoration(
              labelText: 'Land Area (sqft)',
              hintText: 'e.g. 1200',
              prefixIcon: const Icon(Icons.crop_square_rounded,
                  color: AppTheme.textSecondary),
              suffixText: 'sqft',
              suffixStyle: GoogleFonts.poppins(
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '💡 Tip: 1 Cent = 435.6 sqft  |  1 Acre = 43,560 sqft',
            style: GoogleFonts.poppins(
                fontSize: 11, color: AppTheme.textSecondary),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildFloorSelector() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.layers_rounded,
                  color: AppTheme.primary, size: 20),
              const SizedBox(width: 8),
              Text('Number of Floors',
                  style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(
              4,
              (i) {
                final f = i + 1;
                final isSelected = _floors == f;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i < 3 ? 10 : 0),
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _floors = f);
                        context.read<AppProvider>().resetCalculator();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primary
                              : AppTheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: isSelected ? AppTheme.elevatedShadow : null,
                        ),
                        child: Column(
                          children: [
                            Text(
                              '$f',
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : AppTheme.textPrimary,
                              ),
                            ),
                            Text(
                              f == 1 ? 'Floor' : 'Floors',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: isSelected
                                    ? Colors.white70
                                    : AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms, duration: 500.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildPackageSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Construction Package',
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 14),
        ...(_packages.asMap().entries.map((entry) {
          final pkg = entry.value;
          final isSelected = _selectedPackage == pkg['name'];
          final color = pkg['color'] as Color;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedPackage = pkg['name'] as String);
                context.read<AppProvider>().resetCalculator();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isSelected ? color.withValues(alpha: 0.06) : AppTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? color : AppTheme.divider,
                    width: isSelected ? 2 : 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.2),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          )
                        ]
                      : AppTheme.cardShadow,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(pkg['icon'] as IconData,
                          color: color, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                pkg['name'] as String,
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected ? color : AppTheme.textPrimary,
                                ),
                              ),
                              if (pkg['name'] == 'Premium') ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: color,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text('Popular',
                                      style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w600)),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(pkg['desc'] as String,
                              style: GoogleFonts.poppins(
                                  fontSize: 11, color: AppTheme.textSecondary)),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: (pkg['features'] as List<String>)
                                .map((f) => Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(f,
                                          style: GoogleFonts.poppins(
                                              fontSize: 9,
                                              color: color,
                                              fontWeight: FontWeight.w500)),
                                    ))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(pkg['rate'] as String,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: color,
                            )),
                        Text('/sqft',
                            style: GoogleFonts.poppins(
                                fontSize: 9, color: AppTheme.textSecondary)),
                        const SizedBox(height: 8),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? color : Colors.transparent,
                            border: Border.all(
                              color: isSelected ? color : AppTheme.divider,
                              width: 2,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 14)
                              : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
                .animate()
                .fadeIn(delay: Duration(milliseconds: 100 + entry.key * 80))
                .slideY(begin: 0.1, end: 0),
          );
        })),
      ],
    );
  }

  Widget _buildEstimateButton() {
    return Container(
      width: double.infinity,
      height: 58,
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppTheme.elevatedShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: _calculate,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.auto_graph_rounded,
                  color: Colors.white, size: 22),
              const SizedBox(width: 10),
              Text(
                'Calculate Estimate',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultCard(AppProvider provider) {
    final pkg = _packages.firstWhere((p) => p['name'] == _selectedPackage);
    final color = pkg['color'] as Color;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.secondary, AppTheme.secondaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.secondary.withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: CustomPaint(painter: _DotPatternPainter()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.auto_graph_rounded, color: color, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Estimate',
                          style: GoogleFonts.poppins(
                            color: Colors.white60,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '$_selectedPackage Package',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Cost range
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${_formatCost(provider.costLow)}',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        ' – ₹${_formatCost(provider.costHigh)}',
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Estimated total construction cost',
                  style: GoogleFonts.poppins(
                      color: Colors.white38, fontSize: 12),
                ),

                const SizedBox(height: 20),
                Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.1),
                ),
                const SizedBox(height: 16),

                // Breakdown
                _ResultRow(
                    label: 'Land Area',
                    value: '${provider.landSize.toInt()} sqft',
                    icon: Icons.crop_square_rounded),
                const SizedBox(height: 10),
                _ResultRow(
                    label: 'Floors',
                    value: '${provider.floors} Floor${provider.floors > 1 ? 's' : ''}',
                    icon: Icons.layers_rounded),
                const SizedBox(height: 10),
                _ResultRow(
                    label: 'Package',
                    value: provider.selectedPackage,
                    icon: Icons.diamond_rounded,
                    valueColor: color),
                const SizedBox(height: 10),
                _ResultRow(
                    label: 'Construction Time',
                    value: _estimateTime(),
                    icon: Icons.schedule_rounded),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            Navigator.pushNamed(context, '/consultation'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: AppTheme.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.calendar_today_rounded,
                                  color: Colors.white, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                'Book Consultation',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.share_rounded,
                          color: Colors.white, size: 20),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatCost(double cost) {
    if (cost >= 10000000) return '${(cost / 10000000).toStringAsFixed(1)}Cr';
    if (cost >= 100000) return '${(cost / 100000).toStringAsFixed(1)}L';
    return cost.toStringAsFixed(0);
  }

  String _estimateTime() {
    final months = (_floors * 6 + (_floors > 1 ? 3 : 0));
    return '$months–${months + 4} months';
  }
}

class _ResultRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;

  const _ResultRow({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white38, size: 16),
        const SizedBox(width: 8),
        Text(label,
            style: GoogleFonts.poppins(
                color: Colors.white54, fontSize: 12)),
        const Spacer(),
        Text(value,
            style: GoogleFonts.poppins(
              color: valueColor ?? Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            )),
      ],
    );
  }
}

class _DotPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..strokeWidth = 0;
    const step = 20.0;
    for (double x = 0; x < size.width; x += step) {
      for (double y = 0; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotPatternPainter o) => false;
}
