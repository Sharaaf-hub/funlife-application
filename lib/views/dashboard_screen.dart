
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/activity_controller.dart';
import '../controllers/auth_provider.dart';
import 'add_activity_screen.dart';
import 'my_activities_screen.dart';
import 'activity_categories_screen.dart';
import 'explore_activities_screen.dart';
import 'profile_screen.dart';
import '../widgets/custom_bottom_navigation.dart';

class DashboardScreen extends StatefulWidget {
  final bool isDevelopmentMode;

  const DashboardScreen({
    super.key,
    this.isDevelopmentMode = false,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const accent = Color(0xFF247C91);
  static const textColor = Color(0xFF183B4A);

  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!widget.isDevelopmentMode) {
        context.read<ActivityController>().fetchActivities();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final userName = widget.isDevelopmentMode
        ? 'Guest'
        : context.watch<AuthProvider>().currentUser?.displayName ?? 'User';

    return Scaffold(
      backgroundColor: const Color(0xFFF3FAFC),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFEAF6FF),
              Color(0xFFD5EDF3),
              Color(0xFFF3FAFC),
            ],
          ),
        ),
        child: SafeArea(
          child: IndexedStack(
            index: _selectedIndex,
            children: [
              _buildHome(userName),
              const ExploreActivitiesScreen(),
              const AddActivityScreen(),
              const ActivityCategoriesScreen(),
            ],
          ),
        ),
      ),

      // Bottom navigation
      bottomNavigationBar: CustomBottomNavigation(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }

  // Dashboard home page
  Widget _buildHome(String userName) {
    final activityController = context.watch<ActivityController>();

    final activities = activityController.activities;

    final totalActivities = activities.length;

    final completedActivities = activities
        .where((activity) => activity.isCompleted)
        .length;

    final progress = totalActivities == 0
        ? 0.0
        : completedActivities / totalActivities;

    final today = DateUtils.dateOnly(DateTime.now());

    final upcomingActivities = activities.where((activity) {
      return !activity.isCompleted &&
          !DateUtils.dateOnly(activity.date).isBefore(today);
    }).toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome section
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, $userName! 👋',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Ready to make today count?',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF526D78),
                      ),
                    ),
                  ],
                ),
              ),

              // Profile button
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ProfileScreen(),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.account_circle_outlined,
                  color: accent,
                  size: 27,
                ),
                tooltip: 'Profile',
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Activity progress
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF247C91),
                  Color(0xFF399BAA),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Activity Progress',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Colors.white38,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(
                      Color(0xFFB8DCEB),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  totalActivities == 0
                      ? 'Start adding activities to track your progress!'
                      : '$completedActivities of $totalActivities activities completed.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Activity Overview',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),

          const SizedBox(height: 12),

          // Activity summary cards
          Row(
            children: [
              Expanded(
                child: _summaryCard(
                  'Total Activities',
                  totalActivities.toString(),
                  Icons.calendar_today,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryCard(
                  'Completed',
                  completedActivities.toString(),
                  Icons.check_circle_outline,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _actionCard(
                  'Add Activity',
                  Icons.add_circle_outline,
                  () {
                    setState(() {
                      _selectedIndex = 2;
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _actionCard(
                  'Explore',
                  Icons.explore_outlined,
                  () {
                    setState(() {
                      _selectedIndex = 1;
                    });
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Upcoming activities heading
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Upcoming Activities',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
              TextButton(
                onPressed: _openMyActivities,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'View All',
                  style: TextStyle(
                    color: accent,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Loading state
          if (activityController.isLoading)
            _glassCard(
              child: const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: CircularProgressIndicator(
                    color: accent,
                  ),
                ),
              ),
            )

          // Error state
          else if (activityController.errorMessage != null)
            _glassCard(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 36,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Unable to load activities',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      activityController.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF526D78),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        context
                            .read<ActivityController>()
                            .fetchActivities();
                      },
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            )

          // Empty state
          else if (upcomingActivities.isEmpty)
            _glassCard(
              child: const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_available,
                        size: 38,
                        color: accent,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No Upcoming Activities',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Add your next activity to get started.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF526D78),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )

          // Display upcoming activities
          else
            ...upcomingActivities.take(3).map((activity) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _glassCard(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.event_note_outlined,
                          color: accent,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                activity.name,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${activity.category} • ${activity.date.day}/${activity.date.month}/${activity.date.year}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF526D78),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

          const SizedBox(height: 18),
        ],
      ),
    );
  }

  // Open My Activities
  void _openMyActivities() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MyActivitiesScreen(),
      ),
    );
  }

  // Activity summary card
  Widget _summaryCard(
    String title,
    String count,
    IconData icon,
  ) {
    return _glassCard(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: accent,
              size: 24,
            ),
            const SizedBox(height: 10),
            Text(
              count,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF526D78),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Quick action card
  Widget _actionCard(
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: _glassCard(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 17,
            horizontal: 10,
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: accent,
                size: 27,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Reusable glass card
  Widget _glassCard({
    required Widget child,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 12,
          sigmaY: 12,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
