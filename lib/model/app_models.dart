import 'package:cloud_firestore/cloud_firestore.dart';

enum RunMode { prod, acc, dev }

enum FsCollection { rooms, activities }

enum ActivitySchedule { notScheduled, oddWeeks, evenWeeks, everyWeek }

enum ActivityType { recurring, specal }

/// Room class representing a room in the system
class Room {
  final String id;
  final String name;
  final int sortOrder;

  Room({required this.id, required this.name, this.sortOrder = 0});

  /// Create a Room instance from Firestore document
  factory Room.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Room(
      id: doc.id,
      name: data['name'] ?? 'Unknown Room',
      sortOrder: data['sortOrder'] ?? 0,
    );
  }

  /// Create a Room instance from a map
  factory Room.fromMap(Map<String, dynamic> map) {
    return Room(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      sortOrder: map['sortOrder'] ?? 0,
    );
  }

  /// Convert Room to a map for Firestore
  Map<String, dynamic> toMap() {
    return {'name': name, 'sortOrder': sortOrder};
  }

  /// Convert Room to JSON-compatible map
  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'sortOrder': sortOrder};
  }

  /// Create a Room from JSON
  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      sortOrder: json['sortOrder'] ?? 0,
    );
  }

  @override
  String toString() => 'Room(id: $id, name: $name, sortOrder: $sortOrder)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Room &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          sortOrder == other.sortOrder;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ sortOrder.hashCode;

  /// Create a copy of this Room with modified fields
  Room copyWith({String? id, String? name, int? sortOrder}) {
    return Room(
      id: id ?? this.id,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

class ActivityStartEnd {
  final DateTime startDateTime;
  final DateTime endDateTime;

  ActivityStartEnd({required this.startDateTime, required this.endDateTime});

  /// Create from a map
  factory ActivityStartEnd.fromMap(Map<String, dynamic> map) {
    return ActivityStartEnd(
      startDateTime: map['start'] is Timestamp
          ? (map['start'] as Timestamp).toDate()
          : map['start'] is DateTime
          ? map['start'] as DateTime
          : DateTime.parse(map['start'] as String),
      endDateTime: map['end'] is Timestamp
          ? (map['end'] as Timestamp).toDate()
          : map['end'] is DateTime
          ? map['end'] as DateTime
          : DateTime.parse(map['end'] as String),
    );
  }

  /// Convert to map
  Map<String, dynamic> toMap() {
    return {
      'start': Timestamp.fromDate(startDateTime),
      'end': Timestamp.fromDate(endDateTime),
    };
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'start': startDateTime.toIso8601String(),
      'end': endDateTime.toIso8601String(),
    };
  }

  /// Create from JSON
  factory ActivityStartEnd.fromJson(Map<String, dynamic> json) {
    try {
      return ActivityStartEnd(
        startDateTime: json['start'] is String
            ? DateTime.parse(json['start'] as String)
            : json['start'] is DateTime
            ? json['start'] as DateTime
            : DateTime.now(),
        endDateTime: json['end'] is String
            ? DateTime.parse(json['end'] as String)
            : json['end'] is DateTime
            ? json['end'] as DateTime
            : DateTime.now().add(const Duration(hours: 1)),
      );
    } catch (e) {
      // Return default times if parsing fails
      return ActivityStartEnd(
        startDateTime: DateTime.now(),
        endDateTime: DateTime.now().add(const Duration(hours: 1)),
      );
    }
  }

  /// Create a copy of this ActivityStartEnd with modified fields
  ActivityStartEnd copyWith({DateTime? startDateTime, DateTime? endDateTime}) {
    return ActivityStartEnd(
      startDateTime: startDateTime ?? this.startDateTime,
      endDateTime: endDateTime ?? this.endDateTime,
    );
  }

  /// Get the duration of this time slot
  Duration get duration {
    return endDateTime.difference(startDateTime);
  }

  /// Check if this time slot is currently active
  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startDateTime) && now.isBefore(endDateTime);
  }

  /// Check if this time slot has ended
  bool get hasEnded {
    return DateTime.now().isAfter(endDateTime);
  }

  /// Validate the time slot data
  bool get isValid {
    return startDateTime.isBefore(endDateTime);
  }

  @override
  String toString() =>
      'ActivityStartEnd(start: ${startDateTime.toIso8601String()}, end: ${endDateTime.toIso8601String()})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActivityStartEnd &&
          runtimeType == other.runtimeType &&
          startDateTime == other.startDateTime &&
          endDateTime == other.endDateTime;

  @override
  int get hashCode => startDateTime.hashCode ^ endDateTime.hashCode;
}

/// Activity class representing an activity in the system
class Activity {
  final String id;
  final String name;
  final String description;
  final String roomId;
  final List<ActivityStartEnd> startEndTimes;
  final ActivitySchedule
  schedule; // notScheduled, oddWeeks, evenWeeks, everyWeek
  final ActivityType type; // recurring, special
  final DateTime startDate;
  final DateTime endDate;

  Activity({
    required this.id,
    required this.name,
    required this.description,
    required this.roomId,
    required this.startEndTimes,
    required this.schedule,
    required this.startDate,
    required this.endDate,
    required this.type,
  });

  /// Create an Activity instance from Firestore document
  factory Activity.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Activity(
      id: doc.id,
      name: data['name'] ?? 'Unknown Activity',
      description: data['description'] ?? '',
      roomId: data['roomId'] ?? '',
      startEndTimes:
          (data['startEndTimes'] as List<dynamic>?)
              ?.map(
                (item) =>
                    ActivityStartEnd.fromMap(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      schedule: ActivitySchedule.values[data['schedule'] ?? 0],
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      type: ActivityType.values[data['type'] ?? 0],
    );
  }

  /// Create an Activity instance from a map
  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      roomId: map['roomId'] ?? '',
      startEndTimes:
          (map['startEndTimes'] as List<dynamic>?)
              ?.map(
                (item) =>
                    ActivityStartEnd.fromMap(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      schedule: ActivitySchedule.values[map['schedule'] ?? 0],
      startDate: map['startDate'] is Timestamp
          ? (map['startDate'] as Timestamp).toDate()
          : map['startDate'] is DateTime
          ? map['startDate'] as DateTime
          : DateTime.parse(map['startDate'] as String),
      endDate: map['endDate'] is Timestamp
          ? (map['endDate'] as Timestamp).toDate()
          : map['endDate'] is DateTime
          ? map['endDate'] as DateTime
          : DateTime.parse(map['endDate'] as String),
      type: ActivityType.values[map['type'] ?? 0],
    );
  }

  /// Convert Activity to a map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'roomId': roomId,
      'startEndTimes': startEndTimes.map((item) => item.toMap()).toList(),
      'schedule': schedule.index,
      'type': type.index,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
    };
  }

  /// Convert Activity to JSON-compatible map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'roomId': roomId,
      'startEndTimes': startEndTimes.map((item) => item.toJson()).toList(),
      'schedule': schedule.index,
      'type': type.index,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
    };
  }

  /// Create an Activity from JSON
  factory Activity.fromJson(Map<String, dynamic> json) {
    try {
      return Activity(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        description: json['description'] ?? '',
        roomId: json['roomId'] ?? '',
        startEndTimes:
            (json['startEndTimes'] as List<dynamic>?)
                ?.map(
                  (item) =>
                      ActivityStartEnd.fromJson(item as Map<String, dynamic>),
                )
                .toList() ??
            [],
        schedule: ActivitySchedule.values[json['schedule'] ?? 0],
        startDate: json['startDate'] is String
            ? DateTime.parse(json['startDate'] as String)
            : json['startDate'] is DateTime
            ? json['startDate'] as DateTime
            : DateTime.now(),
        endDate: json['endDate'] is String
            ? DateTime.parse(json['endDate'] as String)
            : json['endDate'] is DateTime
            ? json['endDate'] as DateTime
            : DateTime.now().add(const Duration(days: 30)),
        type: ActivityType.values[json['type'] ?? 0],
      );
    } catch (e) {
      // Return a default activity if parsing fails
      return Activity(
        id: json['id'] ?? '',
        name: json['name'] ?? 'Parse Error Activity',
        description: 'Failed to parse activity data: $e',
        roomId: '',
        startEndTimes: [],
        schedule: ActivitySchedule.notScheduled,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
        type: ActivityType.recurring,
      );
    }
  }

  /// Create a copy of this Activity with modified fields
  Activity copyWith({
    String? id,
    String? name,
    String? description,
    String? roomId,
    List<ActivityStartEnd>? startEndTimes,
    ActivitySchedule? schedule,
    DateTime? startDate,
    DateTime? endDate,
    ActivityType? type,
  }) {
    return Activity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      roomId: roomId ?? this.roomId,
      startEndTimes: startEndTimes ?? this.startEndTimes,
      schedule: schedule ?? this.schedule,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      type: type ?? this.type,
    );
  }

  /// Check if the activity is currently active (within start and end dates)
  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }

  /// Check if the activity has ended
  bool get hasEnded {
    return DateTime.now().isAfter(endDate);
  }

  /// Get the duration of the activity in days
  int get durationInDays {
    return endDate.difference(startDate).inDays;
  }

  /// Validate the activity data
  bool get isValid {
    return name.isNotEmpty &&
        startDate.isBefore(endDate) &&
        startEndTimes.isNotEmpty &&
        schedule.index >= 0 &&
        schedule.index <= 3 &&
        type.index >= 0 &&
        type.index <= 1;
  }

  @override
  String toString() =>
      'Activity(id: $id, name: $name, description: $description, roomId: $roomId, '
      'startDate: ${startDate.toIso8601String()}, endDate: ${endDate.toIso8601String()}, '
      'schedule: $schedule, type: $type, startEndTimes: $startEndTimes)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Activity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          description == other.description &&
          roomId == other.roomId &&
          startEndTimes == other.startEndTimes &&
          schedule == other.schedule &&
          type == other.type &&
          startDate == other.startDate &&
          endDate == other.endDate;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      description.hashCode ^
      roomId.hashCode ^
      startEndTimes.hashCode ^
      schedule.hashCode ^
      type.hashCode ^
      startDate.hashCode ^
      endDate.hashCode;
}
