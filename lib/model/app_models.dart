import 'package:cloud_firestore/cloud_firestore.dart';

enum RunMode { prod, acc, dev }

enum FsCollection { rooms, activities }

/// Room class representing a room in the system
class Room {
  final String id;
  final String name;

  Room({required this.id, required this.name});

  /// Create a Room instance from Firestore document
  factory Room.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Room(id: doc.id, name: data['name'] ?? 'Unknown Room');
  }

  /// Create a Room instance from a map
  factory Room.fromMap(Map<String, dynamic> map) {
    return Room(id: map['id'] ?? '', name: map['name'] ?? '');
  }

  /// Convert Room to a map for Firestore
  Map<String, dynamic> toMap() {
    return {'name': name};
  }

  /// Convert Room to JSON-compatible map
  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }

  /// Create a Room from JSON
  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(id: json['id'] ?? '', name: json['name'] ?? '');
  }

  @override
  String toString() => 'Room(id: $id, name: $name)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Room &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name;

  @override
  int get hashCode => id.hashCode ^ name.hashCode;
}

class ActivityStartEnd {
  final DateTime start;
  final DateTime end;

  ActivityStartEnd({required this.start, required this.end});

  /// Create from a map
  factory ActivityStartEnd.fromMap(Map<String, dynamic> map) {
    return ActivityStartEnd(
      start: map['start'] is DateTime
          ? map['start'] as DateTime
          : DateTime.parse(map['start'] as String),
      end: map['end'] is DateTime
          ? map['end'] as DateTime
          : DateTime.parse(map['end'] as String),
    );
  }

  /// Convert to map
  Map<String, dynamic> toMap() {
    return {'start': Timestamp.fromDate(start), 'end': Timestamp.fromDate(end)};
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {'start': start.toIso8601String(), 'end': end.toIso8601String()};
  }

  /// Create from JSON
  factory ActivityStartEnd.fromJson(Map<String, dynamic> json) {
    return ActivityStartEnd(
      start: DateTime.parse(json['start'] as String),
      end: DateTime.parse(json['end'] as String),
    );
  }

  @override
  String toString() =>
      'ActivityStartEnd(start: ${start.toIso8601String()}, end: ${end.toIso8601String()})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActivityStartEnd &&
          runtimeType == other.runtimeType &&
          start == other.start &&
          end == other.end;

  @override
  int get hashCode => start.hashCode ^ end.hashCode;
}

/// Activity class representing an activity in the system
class Activity {
  final String id;
  final String name;
  final String description;
  final List<ActivityStartEnd> startEndTimes;
  final int
  schedule; // 0 = not scheduled, 1 = odd weeks, 2 = even weeks, 3 = every week
  final DateTime startDate;
  final DateTime endDate;

  Activity({
    required this.id,
    required this.name,
    required this.description,
    required this.startEndTimes,
    required this.schedule,
    required this.startDate,
    required this.endDate,
  });

  /// Create an Activity instance from Firestore document
  factory Activity.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Activity(
      id: doc.id,
      name: data['name'] ?? 'Unknown Activity',
      description: data['description'] ?? '',
      startEndTimes:
          (data['startEndTimes'] as List<dynamic>?)
              ?.map(
                (item) =>
                    ActivityStartEnd.fromMap(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      schedule: data['schedule'] ?? 0,
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
    );
  }

  /// Create an Activity instance from a map
  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      startEndTimes:
          (map['startEndTimes'] as List<dynamic>?)
              ?.map(
                (item) =>
                    ActivityStartEnd.fromMap(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      schedule: map['schedule'] ?? 0,
      startDate: map['startDate'] is DateTime
          ? map['startDate'] as DateTime
          : DateTime.parse(map['startDate'] as String),
      endDate: map['endDate'] is DateTime
          ? map['endDate'] as DateTime
          : DateTime.parse(map['endDate'] as String),
    );
  }

  /// Convert Activity to a map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'startEndTimes': startEndTimes.map((item) => item.toMap()).toList(),
      'schedule': schedule,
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
      'startEndTimes': startEndTimes.map((item) => item.toJson()).toList(),
      'schedule': schedule,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
    };
  }

  /// Create an Activity from JSON
  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      startEndTimes:
          (json['startEndTimes'] as List<dynamic>?)
              ?.map(
                (item) =>
                    ActivityStartEnd.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      schedule: json['schedule'] ?? 0,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
    );
  }

  @override
  String toString() =>
      'Activity(id: $id, name: $name, description: $description, '
      'startDate: ${startDate.toIso8601String()}, endDate: ${endDate.toIso8601String()}, '
      'schedule: $schedule, startEndTimes: $startEndTimes)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Activity &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          description == other.description &&
          startEndTimes == other.startEndTimes &&
          schedule == other.schedule &&
          startDate == other.startDate &&
          endDate == other.endDate;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      description.hashCode ^
      startEndTimes.hashCode ^
      schedule.hashCode ^
      startDate.hashCode ^
      endDate.hashCode;
}
