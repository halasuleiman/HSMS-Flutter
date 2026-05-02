import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:gradproject/screens/dashboard/widgets/animated_background.dart';
import 'package:gradproject/screens/dashboard/widgets/sidebar.dart';
import 'package:gradproject/screens/dashboard/widgets/mobile_nav.dart';
import 'package:gradproject/screens/dashboard/widgets/summary_cards.dart';
import 'package:gradproject/screens/dashboard/widgets/patients_section.dart';
import 'package:gradproject/screens/dashboard/widgets/recent_activity.dart';
import 'package:gradproject/screens/dashboard/widgets/recent_notifications.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  String activeTab = 'home';
  final TextEditingController _searchController = TextEditingController();

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  String get formattedDate {
    final now = DateTime.now();
    return DateFormat('EEEE, MMMM d, yyyy').format(now);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 768;

    return Scaffold(
      body: Container(
        color: const Color(0xFF005461),
        child: Row(
          children: [
            if (isDesktop)
              SizedBox(
                width: 260,
                child: Sidebar(
                  activeTab: activeTab,
                  onTabChange: (tab) {
                    setState(() {
                      activeTab = tab;
                    });
                  },
                ),
              ),
            Expanded(
              child: Stack(
                children: [
                  const AnimatedBackground(),
                  _buildMainContent(isDesktop),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: !isDesktop
          ? MobileNav(
        activeTab: activeTab,
        onTabChange: (tab) {
          setState(() {
            activeTab = tab;
          });
        },
      )
          : null,
    );
  }

  Widget _buildMainContent(bool isDesktop) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeader(isDesktop),
          Padding(
            padding: EdgeInsets.all(isDesktop ? 24 : 16),
            child: const Column(
              children: [
                SummaryCards(),
                SizedBox(height: 24),
                PatientsSection(),
                SizedBox(height: 24),
                RecentActivity(),
                SizedBox(height: 24),
                RecentNotifications(),
                SizedBox(height: 24),
                _AuthorizationNotice(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDesktop) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(isDesktop ? 24 : 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 500),
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(-20 * (1 - value), 0),
                            child: Text(
                              '$greeting, Alex',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 600),
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(-20 * (1 - value), 0),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today,
                                  size: 16,
                                  color: Color(0xFF6B7280),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  formattedDate,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              if (isDesktop)
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 600),
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(20 * (1 - value), 0),
                        child: SizedBox(
                          width: 320,
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Search patients, records...',
                              prefixIcon: const Icon(Icons.search, size: 20),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
          if (!isDesktop) ...[
            const SizedBox(height: 16),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 600),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(20 * (1 - value), 0),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search patients, records...',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

class _AuthorizationNotice extends StatelessWidget {
  const _AuthorizationNotice();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF0C7779)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lock_outline,
                    size: 20,
                    color: Color(0xFF0C7779),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'You are viewing data as an Authorized Member. You cannot modify medical records — only view with patient permission.',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF005461),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}