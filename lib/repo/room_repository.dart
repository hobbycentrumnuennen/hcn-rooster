import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hcn_rooster/data/app_data.dart';
import 'package:hcn_rooster/model/app_models.dart';

class RoomRepository {
  RoomRepository._();
  static final RoomRepository instance = RoomRepository._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get the collection name based on run mode
  String _getCollectionName() {
    return AppData.instance.runMode == RunMode.prod ? 'rooms' : 'rooms_acc';
  }

  /// Retrieve all rooms
  Future<List<Room>> getAllRooms() async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection(_getCollectionName())
          .get();
      return querySnapshot.docs.map((doc) => Room.fromFirestore(doc)).toList();
    } catch (e) {
      log('Error retrieving rooms: $e');
      rethrow;
    }
  }

  /// Get a specific room by ID
  Future<Room?> getRoomById(String id) async {
    try {
      final DocumentSnapshot doc = await _firestore
          .collection(_getCollectionName())
          .doc(id)
          .get();
      return doc.exists ? Room.fromFirestore(doc) : null;
    } catch (e) {
      log('Error retrieving room: $e');
      rethrow;
    }
  }

  /// Create a new room
  Future<String> createRoom(Room room) async {
    try {
      CollectionReference colRef = _firestore.collection('rooms');

      Map<String, dynamic> map = room.toMap();
      await colRef.doc(room.id).set(map);

      return room.id;
    } catch (e) {
      log('Error creating room: $e');
      rethrow;
    }
  }

  /// Update an existing room
  Future<void> updateRoom(String id, Room room) async {
    try {
      await _firestore
          .collection(_getCollectionName())
          .doc(id)
          .update(room.toMap());
    } catch (e) {
      log('Error updating room: $e');
      rethrow;
    }
  }

  /// Delete a room
  Future<void> deleteRoom(String id) async {
    try {
      await _firestore.collection(_getCollectionName()).doc(id).delete();
    } catch (e) {
      log('Error deleting room: $e');
      rethrow;
    }
  }

  /// Stream of all rooms for real-time updates
  Stream<List<Room>> getRoomsStream() {
    return _firestore.collection(_getCollectionName()).snapshots().map((
      QuerySnapshot querySnapshot,
    ) {
      return querySnapshot.docs.map((doc) => Room.fromFirestore(doc)).toList();
    });
  }

  /// Search rooms by name
  Future<List<Room>> searchRoomsByName(String query) async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection(_getCollectionName())
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThan: '${query}z')
          .get();
      return querySnapshot.docs.map((doc) => Room.fromFirestore(doc)).toList();
    } catch (e) {
      log('Error searching rooms: $e');
      rethrow;
    }
  }

  /// Get rooms batch by IDs
  Future<List<Room>> getRoomsByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection(_getCollectionName())
          .where(FieldPath.documentId, whereIn: ids)
          .get();
      return querySnapshot.docs.map((doc) => Room.fromFirestore(doc)).toList();
    } catch (e) {
      log('Error retrieving rooms by IDs: $e');
      rethrow;
    }
  }
}
