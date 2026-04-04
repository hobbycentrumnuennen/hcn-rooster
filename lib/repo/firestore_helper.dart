import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hcn_rooster/data/app_data.dart';
import 'package:hcn_rooster/model/app_models.dart';
import 'package:hcn_rooster/repo/room_repository.dart';
import 'package:hcn_rooster/service/dbs.dart';
import 'package:stack_trace/stack_trace.dart';

enum FsCol { logs, trainer, schemas, spreadsheet, mail, metadata, error }

class FirestoreHelper implements Dbs {
  FirestoreHelper._();
  static final FirestoreHelper instance = FirestoreHelper._();

  FirebaseFirestore firestore = FirebaseFirestore.instance;

  /// retrieve all spreadsheet
  @override
  Future<List<Room>> getAllRooms() async {
    return RoomRepository.instance.getAllRooms();
  }

  @override
  Future<String> createRoom(Room room) {
    return RoomRepository.instance.createRoom(room);
  }
}
