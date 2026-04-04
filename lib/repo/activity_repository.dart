import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hcn_rooster/data/app_data.dart';
import 'package:hcn_rooster/model/app_models.dart';

class ActivityRepository {
  ActivityRepository._();
  static final ActivityRepository instance = ActivityRepository._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get the collection name based on run mode
  String _getCollectionName() {
    return AppData.instance.runMode == RunMode.prod
        ? 'activities'
        : 'activities_acc';
  }

  /// Retrieve all activities
  Future<List<Activity>> getAllActivities() async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection(_getCollectionName())
          .get();
      return querySnapshot.docs
          .map((doc) => Activity.fromFirestore(doc))
          .toList();
    } catch (e) {
      log('Error retrieving activities: $e');
      rethrow;
    }
  }

  /// Get a specific activity by ID
  Future<Activity?> getActivityById(String id) async {
    try {
      final DocumentSnapshot doc = await _firestore
          .collection(_getCollectionName())
          .doc(id)
          .get();
      return doc.exists ? Activity.fromFirestore(doc) : null;
    } catch (e) {
      log('Error retrieving activity: $e');
      rethrow;
    }
  }

  /// Create a new activity
  Future<String> createActivity(Activity activity) async {
    try {
      final DocumentReference docRef = await _firestore
          .collection(_getCollectionName())
          .add(activity.toMap());
      return docRef.id;
    } catch (e) {
      log('Error creating activity: $e');
      rethrow;
    }
  }

  /// Update an existing activity
  Future<void> updateActivity(String id, Activity activity) async {
    try {
      await _firestore
          .collection(_getCollectionName())
          .doc(id)
          .update(activity.toMap());
    } catch (e) {
      log('Error updating activity: $e');
      rethrow;
    }
  }

  /// Delete an activity
  Future<void> deleteActivity(String id) async {
    try {
      await _firestore.collection(_getCollectionName()).doc(id).delete();
    } catch (e) {
      log('Error deleting activity: $e');
      rethrow;
    }
  }

  /// Stream of all activities for real-time updates
  Stream<List<Activity>> getActivitiesStream() {
    return _firestore.collection(_getCollectionName()).snapshots().map((
      QuerySnapshot querySnapshot,
    ) {
      return querySnapshot.docs
          .map((doc) => Activity.fromFirestore(doc))
          .toList();
    });
  }

  /// Search activities by name
  Future<List<Activity>> searchActivitiesByName(String query) async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection(_getCollectionName())
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThan: '${query}z')
          .get();
      return querySnapshot.docs
          .map((doc) => Activity.fromFirestore(doc))
          .toList();
    } catch (e) {
      log('Error searching activities: $e');
      rethrow;
    }
  }

  /// Get activities batch by IDs
  Future<List<Activity>> getActivitiesByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection(_getCollectionName())
          .where(FieldPath.documentId, whereIn: ids)
          .get();
      return querySnapshot.docs
          .map((doc) => Activity.fromFirestore(doc))
          .toList();
    } catch (e) {
      log('Error retrieving activities by IDs: $e');
      rethrow;
    }
  }

  /// Get activities by schedule type
  Future<List<Activity>> getActivitiesBySchedule(int schedule) async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection(_getCollectionName())
          .where('schedule', isEqualTo: schedule)
          .get();
      return querySnapshot.docs
          .map((doc) => Activity.fromFirestore(doc))
          .toList();
    } catch (e) {
      log('Error retrieving activities by schedule: $e');
      rethrow;
    }
  }

  /// Get activities by type
  Future<List<Activity>> getActivitiesByType(int type) async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection(_getCollectionName())
          .where('type', isEqualTo: type)
          .get();
      return querySnapshot.docs
          .map((doc) => Activity.fromFirestore(doc))
          .toList();
    } catch (e) {
      log('Error retrieving activities by type: $e');
      rethrow;
    }
  }

  /// Get activities within date range
  Future<List<Activity>> getActivitiesByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection(_getCollectionName())
          .where(
            'startDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
          )
          .where('startDate', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .get();
      return querySnapshot.docs
          .map((doc) => Activity.fromFirestore(doc))
          .toList();
    } catch (e) {
      log('Error retrieving activities by date range: $e');
      rethrow;
    }
  }
}
