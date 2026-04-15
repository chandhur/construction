import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/app_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildProfileCard(context),
                  const SizedBox(height: 20),
                  _buildStatsRow(context),
                  const SizedBox(height: 24),
                  _buildMenuSection(context),
                  const SizedBox(height: 24),
                  _buildAppInfoSection(context),
                  const SizedBox(height: 24),
                  _buildLogoutButton(context),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      automaticallyImplyLeading: false,
      backgroundColor: AppTheme.surface,
      surfaceTintColor: Colors.transparent,
      title: Row(
        children: [
          Text('My Profile', style: Theme.of(context).textTheme.headlineSmall),
          const Spacer(),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              icon: const Icon(Icons.settings_outlined,
                  color: AppTheme.textSecondary, size: 20),
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.darkGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.secondary.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withValues(alpha: 0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(
                  child: Text('R',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      )),
                ),
              ),
              Positioned(
                bottom: 2,
                right: 2,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: AppTheme.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.secondary, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Rajesh Kumar',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    )),
                const SizedBox(height: 2),
                Text('+91 98765 43210',
                    style: GoogleFonts.poppins(
                        color: Colors.white60, fontSize: 13)),
                const SizedBox(height: 2),
                Text('rajesh@email.com',
                    style: GoogleFonts.poppins(
                        color: Colors.white60, fontSize: 12)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.verified_rounded,
                              color: AppTheme.primary, size: 12),
                          const SizedBox(width: 4),
                          Text('Premium Member',
                              style: GoogleFonts.poppins(
                                color: AppTheme.primary,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              )),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {},
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.edit_rounded,
                  color: Colors.white70, size: 18),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildStatsRow(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final stats = [
          {
            'value': '1',
            'label': 'Active\nProjects',
            'icon': Icons.construction_rounded,
            'color': AppTheme.primary,
          },
          {
            'value': '${provider.savedDesigns.length}',
            'label': 'Saved\nDesigns',
            'icon': Icons.bookmark_rounded,
            'color': const Color(0xFF5B6EF5),
          },
          {
            'value': '3',
            'label': 'Consultations\nDone',
            'icon': Icons.calendar_today_rounded,
            'color': AppTheme.success,
          },
        ];

        return Row(
          children: stats.asMap().entries.map((entry) {
            final s = entry.value;
            final color = s['color'] as Color;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: entry.key < 2 ? 12 : 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      vertical: 16, horizontal: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(s['icon'] as IconData,
                            color: color, size: 18),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s['value'] as String,
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        s['label'] as String,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppTheme.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(delay: Duration(milliseconds: 100 * entry.key))
                    .scale(begin: const Offset(0.9, 0.9)),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    final menuGroups = [
      {
        'title': 'My Activity',
        'items': [
          {
            'icon': Icons.home_work_rounded,
            'label': 'My Projects',
            'subtitle': '1 Active, 0 Completed',
            'color': AppTheme.primary,
            'route': null,
          },
          {
            'icon': Icons.bookmark_rounded,
            'label': 'Saved Designs',
            'subtitle': 'View your wishlist',
            'color': const Color(0xFF5B6EF5),
            'route': null,
          },
          {
            'icon': Icons.receipt_long_rounded,
            'label': 'My Quotations',
            'subtitle': '2 pending quotes',
            'color': AppTheme.accent,
            'route': null,
          },
        ],
      },
      {
        'title': 'Support',
        'items': [
          {
            'icon': Icons.chat_bubble_outline_rounded,
            'label': 'Chat with Us',
            'subtitle': 'Online now',
            'color': AppTheme.success,
            'route': '/chat',
          },
          {
            'icon': Icons.calendar_today_rounded,
            'label': 'Book Consultation',
            'subtitle': 'Free site visit',
            'color': const Color(0xFF34C759),
            'route': '/consultation',
          },
          {
            'icon': Icons.help_outline_rounded,
            'label': 'Help & FAQ',
            'subtitle': 'Get answers',
            'color': AppTheme.info,
            'route': null,
          },
        ],
      },
      {
        'title': 'Preferences',
        'items': [
          {
            'icon': Icons.notifications_outlined,
            'label': 'Notifications',
            'subtitle': 'Manage alerts',
            'color': AppTheme.warning,
            'route': null,
          },
          {
            'icon': Icons.language_rounded,
            'label': 'Language',
            'subtitle': 'English',
            'color': AppTheme.textSecondary,
            'route': null,
          },
          {
            'icon': Icons.privacy_tip_outlined,
            'label': 'Privacy Policy',
            'subtitle': 'Read our policy',
            'color': AppTheme.textSecondary,
            'route': null,
          },
        ],
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: menuGroups.asMap().entries.map((groupEntry) {
        final group = groupEntry.value;
        final items = group['items'] as List<Map<String, dynamic>>;
        return Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(group['title'] as String,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppTheme.textSecondary)),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: Column(
                  children: items.asMap().entries.map((itemEntry) {
                    final i = itemEntry.key;
                    final item = itemEntry.value;
                    final color = item['color'] as Color;
                    final isLast = i == items.length - 1;

                    return GestureDetector(
                      onTap: () {
                        if (item['route'] != null) {
                          Navigator.pushNamed(context, item['route'] as String);
                        }
                      },
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(item['icon'] as IconData,
                                      color: color, size: 20),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(item['label'] as String,
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            color: AppTheme.textPrimary,
                                          )),
                                      Text(item['subtitle'] as String,
                                          style: GoogleFonts.poppins(
                                              fontSize: 11,
                                              color: AppTheme.textSecondary)),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded,
                                    color: AppTheme.textLight, size: 20),
                              ],
                            ),
                          ),
                          if (!isLast)
                            const Divider(
                              height: 1,
                              indent: 52,
                              endIndent: 0,
                            ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              )
                  .animate()
                  .fadeIn(
                      delay:
                          Duration(milliseconds: 100 + groupEntry.key * 80))
                  .slideY(begin: 0.05, end: 0),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAppInfoSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primarySurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.home_work_rounded,
                color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Deejos Construction',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppTheme.textPrimary,
                    )),
                Text('Version 1.0.0  •  Build 2024.1',
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('Up to date',
                style: GoogleFonts.poppins(
                  color: AppTheme.success,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                )),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms);
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        color: AppTheme.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.error.withValues(alpha: 0.2)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showLogoutDialog(context),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.logout_rounded,
                  color: AppTheme.error, size: 20),
              const SizedBox(width: 8),
              Text('Sign Out',
                  style: GoogleFonts.poppins(
                    color: AppTheme.error,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: 700.ms);
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Sign Out',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('Are you sure you want to sign out?',
            style: GoogleFonts.poppins(fontSize: 14, color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: GoogleFonts.poppins(
                    color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error,
              minimumSize: const Size(80, 40),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Sign Out',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
