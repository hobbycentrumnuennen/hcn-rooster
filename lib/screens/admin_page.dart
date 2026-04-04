import 'package:flutter/material.dart';
import 'package:hcn_rooster/data/data_builder.dart';
import 'package:hcn_rooster/model/app_models.dart';
import 'package:hcn_rooster/repo/activity_repository.dart';
import 'package:hcn_rooster/service/dbs.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final ActivityRepository _activityRepository = ActivityRepository.instance;
  final TextEditingController _activityNameController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _activityNameController.dispose();
    super.dispose();
  }

  Future<void> _createNewActivity() async {
    if (_activityNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an activity name')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final newActivity = Activity(
        id: '',
        name: _activityNameController.text,
        description: '',
        roomId: 'les1', // Default room for now
        startEndTimes: [],
        schedule: ActivitySchedule.notScheduled,
        type: ActivityType.recurring,
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 30)),
      );
      await _activityRepository.createActivity(newActivity);

      _activityNameController.clear();

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Activity created successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error creating room: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // This method is for demonstration purposes to quickly create a set of predefined rooms
  Future<void> _createAllRooms() async {
    setState(() => _isLoading = true);

    try {
      List<Room> roomsToCreate = DataBuilder.createTestRooms();

      for (final room in roomsToCreate) {
        await Dbs.instance.createRoom(room);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All rooms created successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error creating rooms: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // This method is for demonstration purposes to quickly create a set of predefined rooms
  Future<void> _createAllActivities() async {
    setState(() => _isLoading = true);

    try {
      List<Activity> activitiesToCreate = DataBuilder.createTestActivities();

      for (final activity in activitiesToCreate) {
        await Dbs.instance.createActivity(activity);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All activities created successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error creating rooms: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // This method is for demonstration purposes to quickly create a set of predefined activities
  void _showCreateActivityDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Activity'),
        content: TextField(
          controller: _activityNameController,
          decoration: const InputDecoration(
            hintText: 'Enter activity name',
            border: OutlineInputBorder(),
          ),
          enabled: !_isLoading,
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _isLoading ? null : _createNewActivity,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin - Activity Management')),
      body: Column(
        children: [
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton.icon(
                  onPressed: _showCreateActivityDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Create New Activity'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton.icon(
                  onPressed: _createAllRooms,
                  icon: const Icon(Icons.add),
                  label: const Text('Create all rooms'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton.icon(
                  onPressed: _createAllActivities,
                  icon: const Icon(Icons.add),
                  label: const Text('Create all activities'),
                ),
              ),
            ],
          ),
          Expanded(
            child: StreamBuilder<List<Activity>>(
              stream: _activityRepository.getActivitiesStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final activities = snapshot.data ?? [];

                if (activities.isEmpty) {
                  return const Center(
                    child: Text(
                      'No activities found. Create one to get started!',
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: activities.length,
                  itemBuilder: (context, index) {
                    final activity = activities[index];
                    return ListTile(
                      title: Text(activity.name),
                      subtitle: Text('ID: ${activity.id}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          _showDeleteConfirmation(activity.id, activity.name);
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(String activityId, String activityName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Activity'),
        content: Text('Are you sure you want to delete "$activityName"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteActivity(activityId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteActivity(String activityId) async {
    try {
      await _activityRepository.deleteActivity(activityId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Activity deleted successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error deleting activity: $e')));
      }
    }
  }
}
