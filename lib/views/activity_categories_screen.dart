
import 'package:flutter/material.dart';
import 'explore_activities_screen.dart';

class ActivityCategoriesScreen extends StatelessWidget {
  const ActivityCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF6FF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Explore Categories',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF183B4A),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Discover activities that match your interests.',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF526D78),
                ),
              ),

              const SizedBox(height: 24),

              _buildCategoryCard(
                context,
                title: 'Entertainment',
                description:
                    'Movies, gaming, music and social activities.',
                imagePath: 'assets/images/entertainment_cover.jpg',
                category: 'Entertainment',
              ),

              const SizedBox(height: 20),

              _buildCategoryCard(
                context,
                title: 'Lifestyle',
                description:
                    'Fitness, reading, cooking and outdoor activities.',
                imagePath: 'assets/images/lifestyle_cover.png',
                category: 'Lifestyle',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(
    BuildContext context, {
    required String title,
    required String description,
    required String imagePath,
    required String category,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ExploreActivitiesScreen(
              initialCategory: category,
            ),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF183B4A).withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child: Image.asset(
                imagePath,
                width: double.infinity,
                height: 180,
                fit: BoxFit.cover,
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF183B4A),
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF526D78),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
