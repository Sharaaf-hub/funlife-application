
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/activity_controller.dart';
import '../models/activity.dart';
import 'add_activity_screen.dart';

class ActivityDetailsScreen extends StatelessWidget {
  final Activity activity;

  const ActivityDetailsScreen({
    super.key,
    required this.activity,
  });

  static const Color primaryColor = Color(0xFF247C91);
  static const Color darkColor = Color(0xFF183B4A);
  static const Color secondaryColor = Color(0xFF526D78);
  static const Color backgroundColor = Color(0xFFEAF6FF);

  String _getActivityImage() {
    const exploreImages = {
      'Movie Night': 'assets/images/movie_night.jpg',
      'Gaming Session': 'assets/images/gaming.jpg',
      'Music Time': 'assets/images/music.jpg',
      'Social Outing': 'assets/images/social_outing.jpg',
      'Reading': 'assets/images/reading.jpg',
      'Outdoor Walking': 'assets/images/walking.jpg',
      'Exercise': 'assets/images/exercise.jpg',
      'Cooking': 'assets/images/cooking.jpg',
    };

    if (exploreImages.containsKey(activity.name)) {
      return exploreImages[activity.name]!;
    }

    if (activity.category == 'Entertainment') {
      return 'assets/images/entertainment_cover.jpg';
    }

    return 'assets/images/lifestyle_cover.png';
  }

  // Open the activity editing form
  Future<void> _editActivity(BuildContext context) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddActivityScreen(
          activity: activity,
        ),
      ),
    );

    if (!context.mounted) return;

    if (updated == true) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _toggleCompletion(BuildContext context) async {
    final success = await context
        .read<ActivityController>()
        .toggleCompletion(activity);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? activity.isCompleted
                  ? 'Activity marked as incomplete.'
                  : 'Activity marked as completed!'
              : 'Unable to update activity.',
        ),
      ),
    );

    if (success) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _deleteActivity(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Activity'),
          content: const Text(
            'Are you sure you want to delete this activity?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true || !context.mounted) return;

    final success = await context
        .read<ActivityController>()
        .deleteActivity(activity.id);

    if (!context.mounted) return;

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to delete activity.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = activity.isCompleted;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Activity Details',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: darkColor,
          ),
        ),
        iconTheme: const IconThemeData(color: darkColor),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Activity information card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFD5EAF2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: darkColor.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Activity image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        _getActivityImage(),
                        width: double.infinity,
                        height: 160,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: double.infinity,
                            height: 160,
                            color: const Color(0xFFD5EAF2),
                            child: const Icon(
                              Icons.image_not_supported_outlined,
                              size: 40,
                              color: primaryColor,
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Activity name
                    Text(
                      activity.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: darkColor,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'ACTIVITY INFORMATION',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: secondaryColor,
                      ),
                    ),

                    const SizedBox(height: 18),

                    _detailRow(
                      Icons.category_outlined,
                      'Category',
                      activity.category,
                    ),

                    const SizedBox(height: 14),

                    _detailRow(
                      Icons.calendar_today_outlined,
                      'Date',
                      '${activity.date.day.toString().padLeft(2, '0')}/'
                          '${activity.date.month.toString().padLeft(2, '0')}/'
                          '${activity.date.year}',
                    ),

                    const SizedBox(height: 14),

                    // Activity status
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.flag_outlined,
                          size: 18,
                          color: secondaryColor,
                        ),
                        const SizedBox(width: 12),
                        const SizedBox(
                          width: 85,
                          child: Text(
                            'Status',
                            style: TextStyle(
                              fontSize: 13,
                              color: secondaryColor,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? const Color(0xFFE4F5EA)
                                    : const Color(0xFFFFF3DF),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                isCompleted
                                    ? 'Completed'
                                    : 'Not completed',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isCompleted
                                      ? const Color(0xFF27834A)
                                      : const Color(0xFFAD751D),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                        // Data synchronization status
                        const SizedBox(height: 14),

                        Consumer<ActivityController>(
                          builder: (context, controller, child) {
                            final syncStatus = controller.syncStatus(activity.id);

                            String statusText;
                            IconData statusIcon;
                            Color statusColor;
                            Color statusBackground;

                            switch (syncStatus) {
                              case ActivitySyncStatus.savedOffline:
                                statusText = 'Saved Offline';
                                statusIcon = Icons.cloud_off_outlined;
                                statusColor = const Color(0xFFAD751D);
                                statusBackground = const Color(0xFFFFF3DF);
                                break;

                              case ActivitySyncStatus.syncing:
                                statusText = 'Syncing...';
                                statusIcon = Icons.sync;
                                statusColor = const Color(0xFF247C91);
                                statusBackground = const Color(0xFFD5EDF3);
                                break;

                              case ActivitySyncStatus.synced:
                                statusText = 'Data Synced';
                                statusIcon = Icons.cloud_done_outlined;
                                statusColor = const Color(0xFF27834A);
                                statusBackground = const Color(0xFFE4F5EA);
                                break;
                            }

                            return Row(
                              children: [
                                const Icon(
                                  Icons.cloud_outlined,
                                  size: 18,
                                  color: secondaryColor,
                                ),
                                const SizedBox(width: 12),
                                const SizedBox(
                                  width: 85,
                                  child: Text(
                                    'Sync Status',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: secondaryColor,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusBackground,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            statusIcon,
                                            size: 14,
                                            color: statusColor,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            statusText,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: statusColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),


                    // Activity description
                    if (activity.description.trim().isNotEmpty) ...[
                      const SizedBox(height: 18),
                      const Divider(color: Color(0xFFE7EFF3)),
                      const SizedBox(height: 12),

                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: darkColor,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Text(
                        activity.description,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: secondaryColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Edit button
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: () => _editActivity(context),
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 17,
                  ),
                  label: const Text(
                    'Edit Activity',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Completion button
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: () => _toggleCompletion(context),
                  icon: Icon(
                    isCompleted
                        ? Icons.undo
                        : Icons.check_circle_outline,
                    size: 17,
                  ),
                  label: Text(
                    isCompleted
                        ? 'Mark as Incomplete'
                        : 'Mark as Completed',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Delete button
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: () => _deleteActivity(context),
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 17,
                  ),
                  label: const Text(
                    'Delete Activity',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFB94B5C),
                    side: const BorderSide(
                      color: Color(0xFFD98A96),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Reusable activity information row
  Widget _detailRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 18,
          color: secondaryColor,
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 85,
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: secondaryColor,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: darkColor,
            ),
          ),
        ),
      ],
    );
  }
}
