
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/activity.dart';

class FirebaseHelper {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Generate an activity document ID.
  String generateActivityId() {
    return _firestore.collection('activities').doc().id;
  }

  // Add a new activity.
  Future<void> addActivity(Activity activity) async {
    final user = _auth.currentUser;

    if (user == null || activity.userId != user.uid) {
      throw Exception('Please log in to add an activity.');
    }

    await _firestore
        .collection('activities')
        .doc(activity.id)
        .set(activity.toMap());
  }

  // Get activities belonging to the logged-in user.
  Future<List<Activity>> getActivities() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please log in to view activities.');
    }

    final snapshot = await _firestore
        .collection('activities')
        .where('userId', isEqualTo: user.uid)
        .get();

    return snapshot.docs.map((doc) {
      return Activity.fromMap(doc.id, doc.data());
    }).toList();
  }

  // Update an existing activity.
  Future<void> updateActivity(Activity activity) async {
    final user = _auth.currentUser;

    if (user == null || activity.userId != user.uid) {
      throw Exception('You cannot update this activity.');
    }

    await _firestore
        .collection('activities')
        .doc(activity.id)
        .update(activity.toMap());
  }

  // Delete an activity.
  Future<void> deleteActivity(String activityId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please log in to delete an activity.');
    }

    final document = await _firestore
        .collection('activities')
        .doc(activityId)
        .get();

    if (!document.exists || document.data()?['userId'] != user.uid) {
      throw Exception('You cannot delete this activity.');
    }

    await document.reference.delete();
  }
}
