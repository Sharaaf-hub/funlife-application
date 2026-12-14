
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'add_activity_screen.dart';
import 'favorites_screen.dart';

class ExploreActivitiesScreen extends StatefulWidget {
  final String? initialCategory;

  const ExploreActivitiesScreen({
    super.key,
    this.initialCategory,
  });

  @override
  State<ExploreActivitiesScreen> createState() =>
      _ExploreActivitiesScreenState();
}

class _ExploreActivitiesScreenState
    extends State<ExploreActivitiesScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  String _selectedCategory = 'All';
  final Set<String> _favoriteIds = {};

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory ?? 'All';
    _loadFavorites();
  }

  final List<Map<String, dynamic>> _activities = [
    {
      'id': 'movie',
      'name': 'Movie Night',
      'category': 'Entertainment',
      'description':
          'Enjoy your favourite movies with friends or family. '
          'Prepare some snacks and make it a relaxing movie night.',
      'image': 'assets/images/movie_night.jpg',
      'icon': Icons.movie_outlined,
      'color': Color(0xFF8E7CC3),
    },
    {
      'id': 'gaming',
      'name': 'Gaming Session',
      'category': 'Entertainment',
      'description':
          'Spend some time playing your favourite video games '
          'and enjoy a fun gaming session.',
      'image': 'assets/images/gaming.jpg',
      'icon': Icons.sports_esports_outlined,
      'color': Color(0xFF4E9B91),
    },
    {
      'id': 'music',
      'name': 'Music Time',
      'category': 'Entertainment',
      'description':
          'Listen to your favourite songs, discover new music '
          'or spend time practising an instrument.',
      'image': 'assets/images/music.jpg',
      'icon': Icons.headphones_outlined,
      'color': Color(0xFFD58B62),
    },
    {
      'id': 'social',
      'name': 'Social Outing',
      'category': 'Entertainment',
      'description':
          'Plan an outing with friends, visit a new place '
          'or enjoy some quality time together.',
      'image': 'assets/images/social_outing.jpg',
      'icon': Icons.groups_outlined,
      'color': Color(0xFF6195C5),
    },
    {
      'id': 'reading',
      'name': 'Reading',
      'category': 'Lifestyle',
      'description':
          'Spend time reading a book, learning something new '
          'or enjoying your favourite story.',
      'image': 'assets/images/reading.jpg',
      'icon': Icons.menu_book_outlined,
      'color': Color(0xFF9A8068),
    },
    {
      'id': 'walking',
      'name': 'Outdoor Walking',
      'category': 'Lifestyle',
      'description':
          'Take a refreshing walk outdoors and enjoy '
          'some time away from your daily routine.',
      'image': 'assets/images/walking.jpg',
      'icon': Icons.directions_walk_outlined,
      'color': Color(0xFF6C9D75),
    },
    {
      'id': 'exercise',
      'name': 'Exercise',
      'category': 'Lifestyle',
      'description':
          'Stay active with a workout session and make '
          'physical activity part of your routine.',
      'image': 'assets/images/exercise.jpg',
      'icon': Icons.fitness_center_outlined,
      'color': Color(0xFFC17B75),
    },
    {
      'id': 'cooking',
      'name': 'Cooking',
      'category': 'Lifestyle',
      'description':
          'Try a new recipe, prepare your favourite meal '
          'or improve your cooking skills.',
      'image': 'assets/images/cooking.jpg',
      'icon': Icons.restaurant_outlined,
      'color': Color(0xFFD19A50),
    },
  ];

  // Load the user's saved favourites from Firestore.
  Future<void> _loadFavorites() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .get();

      if (!mounted) return;

      setState(() {
        _favoriteIds.clear();

        for (var document in snapshot.docs) {
          _favoriteIds.add(document.id);
        }
      });
    } catch (e) {
      debugPrint('Error loading favorites: $e');
    }
  }

  // Add or remove an activity from favourites.
  Future<void> _toggleFavorite(
    Map<String, dynamic> activity,
  ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to save favorites.'),
        ),
      );
      return;
    }

    final activityId = activity['id'].toString();

    final favoriteRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(activityId);

    final wasFavorite = _favoriteIds.contains(activityId);

    // Update the heart immediately.
    setState(() {
      if (wasFavorite) {
        _favoriteIds.remove(activityId);
      } else {
        _favoriteIds.add(activityId);
      }
    });

    try {
      if (wasFavorite) {
        await favoriteRef.delete();
      } else {
        await favoriteRef.set({
          'name': activity['name'],
          'category': activity['category'],
          'description': activity['description'],
          'image': activity['image'],
        });
      }
    } catch (e) {
      // Restore the previous state if saving fails.
      if (!mounted) return;

      setState(() {
        if (wasFavorite) {
          _favoriteIds.add(activityId);
        } else {
          _favoriteIds.remove(activityId);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to update favorites.'),
        ),
      );
    }
  }

  List<Map<String, dynamic>> get _filteredActivities {
    return _activities.where((activity) {
      final matchesCategory =
          _selectedCategory == 'All' ||
          activity['category'] == _selectedCategory;

      final matchesSearch = activity['name']
          .toString()
          .toLowerCase()
          .contains(_searchController.text.toLowerCase());

      return matchesCategory && matchesSearch;
    }).toList();
  }

  Widget _buildActivityImage(
    Map<String, dynamic> activity, {
    required double height,
    required double width,
    double radius = 14,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        activity['image'],
        height: height,
        width: width,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: height,
            width: width,
            color: (activity['color'] as Color)
                .withValues(alpha: 0.12),
            child: Icon(
              activity['icon'] as IconData,
              size: 30,
              color: activity['color'] as Color,
            ),
          );
        },
      ),
    );
  }

  void _showActivityDetails(Map<String, dynamic> activity) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              _buildActivityImage(
                activity,
                height: 180,
                width: double.infinity,
                radius: 16,
              ),

              const SizedBox(height: 18),

              Text(
                activity['name'],
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF183B4A),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                activity['category'],
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF247C91),
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 16),

              Text(
                activity['description'],
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: Color(0xFF526D78),
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddActivityScreen(
                          initialName: activity['name'],
                          initialCategory: activity['category'],
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'Add to My Activities',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF247C91),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                  },
                  child: const Text('Close'),
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayedActivities = _filteredActivities;

    return Scaffold(
      backgroundColor: const Color(0xFFEAF6FF),

      // Back arrow appears only when opened from Categories.
      appBar: widget.initialCategory != null
          ? AppBar(
              backgroundColor: const Color(0xFFEAF6FF),
              foregroundColor: const Color(0xFF183B4A),
              elevation: 0,
            )
          : null,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Explore heading and Favorites shortcut.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Explore Activities',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF183B4A),
                    ),
                  ),
                  IconButton(
                    tooltip: 'My Favorites',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const FavoritesScreen(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.favorite,
                      color: Colors.redAccent,
                      size: 25,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              const Text(
                'Discover activities and find something fun to do.',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF526D78),
                ),
              ),

              const SizedBox(height: 22),

              // Search field.
              TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {});
                },
                decoration: InputDecoration(
                  hintText: 'Search activities...',
                  hintStyle: const TextStyle(fontSize: 13),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF247C91),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Category filters.
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip('All'),
                    const SizedBox(width: 10),
                    _buildFilterChip('Entertainment'),
                    const SizedBox(width: 10),
                    _buildFilterChip('Lifestyle'),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Activity Ideas',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF183B4A),
                    ),
                  ),
                  Text(
                    '${displayedActivities.length} activities',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF526D78),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              if (displayedActivities.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: Text(
                      'No activities found.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF526D78),
                      ),
                    ),
                  ),
                )
              else
                ...displayedActivities.map(
                  (activity) => _buildActivityCard(activity),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String category) {
    final isSelected = _selectedCategory == category;

    return ChoiceChip(
      label: Text(category),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedCategory = category;
        });
      },
      selectedColor: const Color(0xFF247C91),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        fontSize: 12,
        color: isSelected ? Colors.white : const Color(0xFF526D78),
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _buildActivityCard(Map<String, dynamic> activity) {
    final isFavorite = _favoriteIds.contains(activity['id']);

    return GestureDetector(
      onTap: () {
        _showActivityDetails(activity);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF183B4A)
                  .withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            _buildActivityImage(
              activity,
              height: 76,
              width: 100,
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity['name'],
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF183B4A),
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    activity['category'],
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF526D78),
                    ),
                  ),
                ],
              ),
            ),

            IconButton(
              onPressed: () {
                _toggleFavorite(activity);
              },
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite
                    ? Colors.redAccent
                    : const Color(0xFF526D78),
              ),
            ),

            const Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: Color(0xFF8299A2),
            ),
          ],
        ),
      ),
    );
  }
}
