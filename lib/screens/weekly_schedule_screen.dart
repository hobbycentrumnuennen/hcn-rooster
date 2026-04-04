import 'package:flutter/material.dart';
import 'package:hcn_rooster/model/app_models.dart';
import 'package:hcn_rooster/screens/admin_page.dart';
import 'package:hcn_rooster/service/dbs.dart';
import 'package:intl/intl.dart';

class WeeklyScheduleScreen extends StatefulWidget {
  const WeeklyScheduleScreen({super.key});

  @override
  State<WeeklyScheduleScreen> createState() => _WeeklyScheduleScreenState();
}

class _WeeklyScheduleScreenState extends State<WeeklyScheduleScreen> {
  DateTime _currentWeekStart = _getStartOfWeek(DateTime.now());
  final double _hourHeight = 60.0;
  final int _startHour = 8;
  final int _endHour = 23;

  static DateTime _getStartOfWeek(DateTime date) {
    int diff = date.weekday - 1;
    return DateTime(
      date.year,
      date.month,
      date.day,
    ).subtract(Duration(days: diff));
  }

  void _changeWeek(int weeks) {
    setState(() {
      _currentWeekStart = _currentWeekStart.add(Duration(days: 7 * weeks));
    });
  }

  @override
  Widget build(BuildContext context) {
    // Format for header: "Mon 12/05"
    final weekEnd = _currentWeekStart.add(const Duration(days: 6));
    final title =
        "${DateFormat('MMM d').format(_currentWeekStart)} - ${DateFormat('MMM d').format(weekEnd)}";

    return Scaffold(
      appBar: AppBar(
        title: const Text('Room Occupation Grid'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _changeWeek(-1),
          ),
          Center(
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _changeWeek(1),
          ),
          IconButton(
            icon: const Icon(Icons.today),
            onPressed: () {
              setState(() {
                _currentWeekStart = _getStartOfWeek(DateTime.now());
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const AdminPage()),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Room>>(
        future: Dbs.instance.getAllRooms(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final occupations = snapshot.data ?? [];
          return _buildWeekGrid(occupations);
        },
      ),
    );
  }

  Widget _buildWeekGrid(List<Room> occupations) {
    return Column(
      children: [
        _buildDaysHeader(),
        Expanded(
          child: SingleChildScrollView(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTimeColumn(),
                Expanded(
                  child: Stack(
                    children: [
                      _buildGridBackground(),
                      ...occupations.map((room) => _buildEventCard(room)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDaysHeader() {
    return Row(
      children: [
        const SizedBox(width: 50), // Time column width
        ...List.generate(7, (index) {
          final date = _currentWeekStart.add(Duration(days: index));
          final isToday = DateUtils.isSameDay(date, DateTime.now());
          return Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              color: isToday ? Colors.blue : null,
              child: Column(
                children: [
                  Text(
                    DateFormat('E').format(date),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isToday ? Colors.blue : null,
                    ),
                  ),
                  Text(
                    DateFormat('d').format(date),
                    style: TextStyle(color: isToday ? Colors.blue : null),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTimeColumn() {
    return SizedBox(
      width: 50,
      child: Column(
        children: List.generate(_endHour - _startHour + 1, (index) {
          final hour = _startHour + index;
          return SizedBox(
            height: _hourHeight,
            child: Center(
              child: Text(
                '$hour:00',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildGridBackground() {
    return Column(
      children: List.generate(_endHour - _startHour + 1, (index) {
        return Container(
          height: _hourHeight,
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: Colors.grey)),
          ),
          child: Row(
            children: List.generate(7, (dayIndex) {
              return Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(left: BorderSide(color: Colors.grey)),
                  ),
                ),
              );
            }),
          ),
        );
      }),
    );
  }

  Widget _buildEventCard(Room room) {
    return Positioned(
      left: 0,
      top: 0,
      child: Container(
        width: 100, // Placeholder width
        height: 50, // Placeholder height
        color: Colors.green,
        child: Text(room.name), // Display room name for now
      ),
    );
  }
}
