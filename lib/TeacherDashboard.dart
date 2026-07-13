import 'package:attandance_system/AddCourseToSectionScreen.dart';
import 'package:attandance_system/AddStudentToCourseScreen.dart';
import 'package:attandance_system/AddTimetableScreen%20.dart';
import 'package:attandance_system/LoginScreen.dart';
import 'package:attandance_system/MarkAttendanceScreen.dart';
import 'package:attandance_system/NotificationsScreen.dart';
import 'package:attandance_system/FirebaseService.dart';
import 'package:flutter/material.dart';

class TeacherDashboard extends StatefulWidget {
  @override
  _TeacherDashboardState createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  String _currentDay = 'Monday';
  List<Map<String, dynamic>> _schedule = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _currentDay = _getDayOfWeek();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    setState(() {
      _isLoading = true;
    });
    final teacherId = FirebaseService.currentUser?['username'] ?? '';
    final data = await FirebaseService.getTimetableForTeacher(teacherId, _currentDay);
    setState(() {
      _schedule = data;
      _isLoading = false;
    });
  }

  String _getDayOfWeek() {
    List<String> days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[DateTime.now().weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Teacher Dashboard'),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => NotificationsScreen()),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, size: 40, color: Colors.blue),
                    ),
                    SizedBox(height: 10),
                    Text(
                      FirebaseService.currentUser?['name'] ?? 'Teacher Name',
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.book),
              title: Text('Add Course to Section'),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddCourseToSectionScreen(),
                  ),
                );
                _loadSchedule();
              },
            ),
            ListTile(
              leading: Icon(Icons.person_add),
              title: Text('Add Student to Course'),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddStudentToCourseScreen(),
                  ),
                );
                _loadSchedule();
              },
            ),
            ListTile(
              leading: Icon(Icons.schedule),
              title: Text('Add Timetable'),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AddTimetableScreen()),
                );
                _loadSchedule();
              },
            ),
            ListTile(
              leading: Icon(Icons.check_circle),
              title: Text('Mark Attendance'),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MarkAttendanceScreen(),
                  ),
                );
                _loadSchedule();
              },
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.logout),
              title: Text('Logout'),
              onTap: () {
                FirebaseService.signOut();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => LoginScreen()),
                );
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Today\'s Schedule - $_currentDay',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : _schedule.isEmpty
                      ? Center(
                          child: Text(
                            'No classes scheduled for today.',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _schedule.length,
                          itemBuilder: (context, index) {
                            final item = _schedule[index];
                            return Card(
                              elevation: 3,
                              margin: EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: CircleAvatar(child: Text('${index + 1}')),
                                title: Text(item['courseName'] ?? 'Course Name'),
                                subtitle: Text(
                                  '${item['sectionName']} • ${item['time']}\n${item['venue']}',
                                ),
                                isThreeLine: true,
                                trailing: Icon(Icons.arrow_forward_ios, size: 16),
                                onTap: () {
                                  // Navigate to course details
                                },
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
