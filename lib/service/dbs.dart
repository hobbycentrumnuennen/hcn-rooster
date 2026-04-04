import 'package:hcn_rooster/model/app_models.dart';
import 'package:hcn_rooster/repo/firestore_helper.dart';

abstract class Dbs {
  static Dbs instance = FirestoreHelper.instance;

  Future<String> createRoom(Room room);
  Future<List<Room>> getAllRooms();

  Future<String> createActivity(Activity activity);
  Future<List<Activity>> getAllActivities();
}
