
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'add_activity_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  static const Color primaryColor = Color(0xFF247C91);
  static const Color darkColor = Color(0xFF183B4A);
  static const Color backgroundColor = Color(0xFFEAF6FF);

  // Remove activity from favorites
  Future<void> _removeFavorite(String favoriteId) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(favoriteId)
        .delete();
  }

  // Open Add Activity screen with predefined details
  void _openAddActivity(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddActivityScreen(
          initialName: data['name'] ?? '',
          initialCategory: data['category'] ?? 'Entertainment',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please log in to view your favourites.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'My Favorites',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: darkColor,
          ),
        ),
        backgroundColor: backgroundColor,
        foregroundColor: darkColor,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('favorites')
            .snapshots(),
        builder: (context, snapshot) {
          // Show loading only when no data is available yet.
          if (!snapshot.hasData &&
              snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            );
          }

          // Show an error only when no data is available.
          if (snapshot.hasError && !snapshot.hasData) {
            return const Center(
              child: Text('Unable to load favourites.'),
            );
          }

          final favorites = snapshot.data?.docs ?? [];

          // Display an empty message when there are no favorites.
          if (favorites.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 65,
                      color: Color(0xFF91AAB4),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'No Favorites Yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: darkColor,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Save activities from Explore to see them here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF526D78),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // Display favorite activities.
          return ListView.builder(
            padding: const EdgeInsets.all(18),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final document = favorites[index];
              final data = document.data() as Map<String, dynamic>;

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: darkColor.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),

                  // Tap the card to add this activity.
                  onTap: () {
                    _openAddActivity(context, data);
                  },

                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        // Activity image.
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            data['image'] ?? '',
                            width: 90,
                            height: 75,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 90,
                                height: 75,
                                color: const Color(0xFFD5EAF2),
                                child: const Icon(
                                  Icons.image_outlined,
                                  color: primaryColor,
                                ),
                              );
                            },
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Activity information.
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data['name'] ?? 'Activity',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: darkColor,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                data['category'] ?? '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF526D78),
                                ),
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'Tap to add activity',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: primaryColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Remove from favorites.
                        IconButton(
                          tooltip: 'Remove from favorites',
                          onPressed: () async {
                            try {
                              await _removeFavorite(document.id);

                              if (!context.mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Removed from favorites.',
                                  ),
                                ),
                              );
                            } catch (e) {
                              if (!context.mounted) return;

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Unable to remove favorite.',
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(
                            Icons.favorite,
                            color: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
