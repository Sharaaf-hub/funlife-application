
import 'package:flutter/material.dart';

import '../models/activity.dart';
import '../views/activity_details_screen.dart';

class ActivityCard extends StatelessWidget {
  final Activity activity;

  const ActivityCard({
    super.key,
    required this.activity,
  });

  @override
  Widget build(BuildContext context) {
    final completed = activity.isCompleted;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ActivityDetailsScreen(
              activity: activity,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFFB8DCEB),
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF6FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                activity.category == 'Entertainment'
                    ? Icons.movie_outlined
                    : Icons.favorite_outline,
                color: const Color(0xFF247C91),
                size: 25,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF183B4A),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    activity.category,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF526D78),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${activity.date.day}/${activity.date.month}/${activity.date.year}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF526D78),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              completed ? Icons.check_circle : Icons.arrow_forward_ios,
              size: completed ? 21 : 16,
              color: completed
                  ? Colors.green
                  : const Color(0xFF247C91),
            ),
          ],
        ),
      ),
    );
  }
}
