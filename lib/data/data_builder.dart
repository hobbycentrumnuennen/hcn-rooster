import 'package:hcn_rooster/data/app_data.dart';
import 'package:hcn_rooster/model/app_models.dart';

class DataBuilder {
  /// Create a list of test rooms for development/demo purposes
  static List<Room> createTestRooms() {
    final List<Room> roomsToCreate = [];
    roomsToCreate.add(Room(id: 'les1', name: 'Leslokaal 1', sortOrder: 1));
    roomsToCreate.add(Room(id: 'les2', name: 'Leslokaal 2', sortOrder: 2));
    roomsToCreate.add(
      Room(id: 'kof', name: 'Ontvangs en kofferuimte', sortOrder: 3),
    );
    roomsToCreate.add(Room(id: 'stu', name: 'Studio', sortOrder: 4));
    roomsToCreate.add(Room(id: 'ate', name: 'Atelier', sortOrder: 5));
    roomsToCreate.add(Room(id: 'ker', name: 'Keramiekruimte', sortOrder: 6));
    roomsToCreate.add(Room(id: 'tif', name: 'Tiffanyruimte', sortOrder: 7));
    roomsToCreate.add(Room(id: '3d', name: '3D-printer ruimte', sortOrder: 8));
    roomsToCreate.add(Room(id: 'hw', name: 'houwerkruimte', sortOrder: 9));
    roomsToCreate.add(Room(id: 'mw', name: 'metaalwerkruimte', sortOrder: 10));
    roomsToCreate.add(Room(id: 'ets', name: 'etsruimte', sortOrder: 11));
    roomsToCreate.add(
      Room(id: 'hk', name: 'houtkloppersruimte', sortOrder: 12),
    );
    return roomsToCreate;
  }

  /// Create a list of test activities for development/demo purposes
  static List<Activity> createTestActivities() {
    final List<Activity> activitiesToCreate = [];

    activitiesToCreate.add(
      Activity(
        id: 'frans 1',
        name: 'Frans 1',
        description: 'Franse les door Frans docent',
        roomId: 'les1',
        startDate: AppData.defaultStartDate,
        endDate: AppData.defaultStartEndDate,
        schedule: ActivitySchedule.everyWeek,
        type: ActivityType.recurring,
        startEndTimes: [
          ActivityStartEnd(
            startDateTime: DateTime(2025, 1, 5, 9, 0),
            endDateTime: DateTime(2025, 1, 5, 12, 0),
          ),
        ],
      ),
    );

    activitiesToCreate.add(
      Activity(
        id: 'keramiek 1',
        name: 'Keramiek ',
        description: 'Keramiek les door keramiek docent',
        roomId: 'ker',
        startDate: AppData.defaultStartDate,
        endDate: AppData.defaultStartEndDate,
        schedule: ActivitySchedule.everyWeek,
        type: ActivityType.recurring,
        startEndTimes: [
          ActivityStartEnd(
            startDateTime: DateTime(2025, 1, 5, 12, 0),
            endDateTime: DateTime(2025, 1, 5, 15, 30),
          ),
        ],
      ),
    );

    activitiesToCreate.add(
      Activity(
        id: 'vve 1',
        name: 'Vve Huurt ruimte ',
        description: 'Vve Huurt ruimte',
        roomId: 'kof',
        startDate: AppData.defaultStartDate,
        endDate: AppData.defaultStartEndDate,
        schedule: ActivitySchedule.notScheduled,
        type: ActivityType.specal,
        startEndTimes: [
          ActivityStartEnd(
            startDateTime: DateTime(2025, 1, 6, 19, 0),
            endDateTime: DateTime(2025, 1, 6, 21, 30),
          ),
        ],
      ),
    );

    return activitiesToCreate;
  }
}
