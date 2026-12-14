
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../models/activity.dart';
import '../database/firebase_helper.dart';

enum ActivitySyncStatus {
  savedOffline,
  syncing,
  synced,
}

class ActivityController extends ChangeNotifier {
  final FirebaseHelper _firebaseHelper = FirebaseHelper();
  final Connectivity _connectivity = Connectivity();

  List<Activity> _activities = [];

  bool _isLoading = false;
  bool _hasNetwork = true;
  String? _errorMessage;

  StreamSubscription<List<ConnectivityResult>>?
      _connectivitySubscription;

  final Map<String, ActivitySyncStatus> _syncStatuses = {};

  List<Activity> get activities => _activities;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  ActivitySyncStatus syncStatus(String activityId) {
    return _syncStatuses[activityId] ??
        ActivitySyncStatus.synced;
  }

  // Check connectivity and listen for changes.
  ActivityController() {
    _initializeConnectivity();
  }

  Future<void> _initializeConnectivity() async {
    try {
      final results = await _connectivity.checkConnectivity();

      _hasNetwork = results.any(
        (result) => result != ConnectivityResult.none,
      );

      _updatePendingStatuses();
    } catch (_) {
      _hasNetwork = false;
    }

    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen((results) {
      _hasNetwork = results.any(
        (result) => result != ConnectivityResult.none,
      );

      _updatePendingStatuses();
    });
  }

  void _updatePendingStatuses() {
    for (final id in _syncStatuses.keys.toList()) {
      if (_syncStatuses[id] != ActivitySyncStatus.synced) {
        _syncStatuses[id] = _hasNetwork
            ? ActivitySyncStatus.syncing
            : ActivitySyncStatus.savedOffline;
      }
    }

    notifyListeners();
  }

  Future<void> _prepareSync(String activityId) async {
    try {
      final results = await _connectivity.checkConnectivity();

      _hasNetwork = results.any(
        (result) => result != ConnectivityResult.none,
      );
    } catch (_) {
      _hasNetwork = false;
    }

    _syncStatuses[activityId] = _hasNetwork
        ? ActivitySyncStatus.syncing
        : ActivitySyncStatus.savedOffline;

    notifyListeners();
  }

  // Retrieve activities from Firestore.
  Future<void> fetchActivities() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _activities = await _firebaseHelper.getActivities();

      _activities.sort((a, b) => a.date.compareTo(b.date));
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Add an activity immediately and synchronize in the background.
  Future<bool> addActivity(Activity activity) async {
    _errorMessage = null;

    try {
      final id = _firebaseHelper.generateActivityId();

      final newActivity = Activity(
        id: id,
        userId: activity.userId,
        name: activity.name,
        description: activity.description,
        category: activity.category,
        date: activity.date,
        isCompleted: activity.isCompleted,
      );

      _activities.add(newActivity);
      _activities.sort((a, b) => a.date.compareTo(b.date));

      await _prepareSync(id);

      unawaited(_syncNewActivity(newActivity));

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> _syncNewActivity(Activity activity) async {
    try {
      await _firebaseHelper.addActivity(activity);

      _syncStatuses[activity.id] = ActivitySyncStatus.synced;
      notifyListeners();
    } catch (e) {
      _activities.removeWhere(
        (item) => item.id == activity.id,
      );

      _syncStatuses.remove(activity.id);
      _errorMessage = e.toString();

      notifyListeners();
    }
  }

  // Update an activity immediately and synchronize in the background.
  Future<bool> updateActivity(Activity activity) async {
    _errorMessage = null;

    final index = _activities.indexWhere(
      (item) => item.id == activity.id,
    );

    if (index == -1) {
      _errorMessage = 'Activity not found.';
      return false;
    }

    final previousActivity = _activities[index];

    _activities[index] = activity;
    _activities.sort((a, b) => a.date.compareTo(b.date));

    await _prepareSync(activity.id);

    unawaited(
      _syncUpdatedActivity(activity, previousActivity),
    );

    return true;
  }

  Future<void> _syncUpdatedActivity(
    Activity updatedActivity,
    Activity previousActivity,
  ) async {
    try {
      await _firebaseHelper.updateActivity(updatedActivity);

      _syncStatuses[updatedActivity.id] =
          ActivitySyncStatus.synced;

      notifyListeners();
    } catch (e) {
      final index = _activities.indexWhere(
        (item) => item.id == updatedActivity.id,
      );

      if (index != -1) {
        _activities[index] = previousActivity;
        _activities.sort((a, b) => a.date.compareTo(b.date));
      }

      _syncStatuses[updatedActivity.id] =
          ActivitySyncStatus.synced;

      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Delete an activity.
  Future<bool> deleteActivity(String activityId) async {
    _errorMessage = null;

    try {
      await _firebaseHelper.deleteActivity(activityId);

      _activities.removeWhere(
        (activity) => activity.id == activityId,
      );

      _syncStatuses.remove(activityId);
      notifyListeners();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Change activity completion status.
  Future<bool> toggleCompletion(Activity activity) async {
    final updatedActivity = Activity(
      id: activity.id,
      userId: activity.userId,
      name: activity.name,
      description: activity.description,
      category: activity.category,
      date: activity.date,
      isCompleted: !activity.isCompleted,
    );

    return updateActivity(updatedActivity);
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
