
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/activity_controller.dart';
import '../models/activity.dart';
import '../widgets/activity_card.dart';

class MyActivitiesScreen extends StatefulWidget {
  const MyActivitiesScreen({super.key});

  @override
  State<MyActivitiesScreen> createState() => _MyActivitiesScreenState();
}

class _MyActivitiesScreenState extends State<MyActivitiesScreen> {
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ActivityController>().fetchActivities();
    });
  }

  List<Activity> _filterActivities(List<Activity> activities) {
    final today = DateTime.now();

    if (_selectedFilter == 'Completed') {
      return activities.where((activity) => activity.isCompleted).toList();
    }

    if (_selectedFilter == 'Upcoming') {
      return activities.where((activity) {
        return !activity.isCompleted &&
            !activity.date.isBefore(
              DateTime(today.year, today.month, today.day),
            );
      }).toList();
    }

    return activities;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF6FF),

      // Back navigation
      appBar: AppBar(
        backgroundColor: const Color(0xFFEAF6FF),
        foregroundColor: const Color(0xFF183B4A),
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back),
        ),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My Activities',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF183B4A),
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Keep track of the activities you have planned.',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF526D78),
                ),
              ),

              const SizedBox(height: 22),

              // Activity filters
              Wrap(
                spacing: 8,
                children: ['All', 'Upcoming', 'Completed'].map((filter) {
                  final isSelected = _selectedFilter == filter;

                  return ChoiceChip(
                    label: Text(filter),
                    selected: isSelected,
                    selectedColor: const Color(0xFF247C91),
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      fontSize: 13,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF183B4A),
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 18),

              // Activity list
              Expanded(
                child: Consumer<ActivityController>(
                  builder: (context, controller, child) {
                    if (controller.isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF247C91),
                        ),
                      );
                    }

                    if (controller.errorMessage != null &&
                        controller.activities.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.cloud_off_outlined,
                              size: 45,
                              color: Color(0xFF526D78),
                            ),

                            const SizedBox(height: 12),

                            const Text(
                              'Unable to load activities.',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF183B4A),
                              ),
                            ),

                            const SizedBox(height: 12),

                            ElevatedButton(
                              onPressed: controller.fetchActivities,
                              child: const Text('Try Again'),
                            ),
                          ],
                        ),
                      );
                    }

                    final activities =
                        _filterActivities(controller.activities);

                    if (activities.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.event_note_outlined,
                              size: 55,
                              color: Color(0xFF7895A0),
                            ),

                            const SizedBox(height: 14),

                            Text(
                              _selectedFilter == 'All'
                                  ? 'No activities yet'
                                  : 'No $_selectedFilter activities',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF183B4A),
                              ),
                            ),

                            const SizedBox(height: 6),

                            const Text(
                              'Your activities will appear here.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF526D78),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      color: const Color(0xFF247C91),
                      onRefresh: controller.fetchActivities,
                      child: ListView.separated(
                        itemCount: activities.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final activity = activities[index];

                          return ActivityCard(activity: activity);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
