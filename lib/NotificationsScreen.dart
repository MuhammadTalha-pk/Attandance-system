import 'package:attandance_system/LoginScreen.dart';
import 'package:attandance_system/ViewAttendanceScreen.dart';
import 'package:attandance_system/FirebaseService.dart';
import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final teacherId = FirebaseService.currentUser?['username'] ?? '';
    return Scaffold(
      appBar: AppBar(title: Text('Notifications')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: FirebaseService.getClaimsStreamForTeacher(teacherId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error loading notifications'));
          }
          final claims = snapshot.data ?? [];
          final pendingClaims = claims.where((c) => c['status'] == 'Pending').toList();

          if (pendingClaims.isEmpty) {
            return Center(child: Text('No pending attendance claims.'));
          }

          return ListView.builder(
            itemCount: pendingClaims.length,
            itemBuilder: (context, index) {
              final claim = pendingClaims[index];
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: Colors.orange,
                          child: Icon(Icons.notification_important, color: Colors.white),
                        ),
                        title: Text('Attendance Claim - ${claim['courseName']}'),
                        subtitle: Text(
                          'From: ${claim['studentName']} (${claim['studentRegNo']})\nDate: ${claim['date']}',
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          'Reason: ${claim['reason']}',
                          style: TextStyle(fontStyle: FontStyle.italic, color: Colors.black87),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () async {
                              await FirebaseService.updateClaimStatus(
                                claimId: claim['id'] as String,
                                status: 'Rejected',
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Claim rejected')),
                              );
                            },
                            style: TextButton.styleFrom(foregroundColor: Colors.red),
                            child: Text('REJECT'),
                          ),
                          SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () async {
                              await FirebaseService.updateClaimStatus(
                                claimId: claim['id'] as String,
                                status: 'Approved',
                                courseSectionId: claim['courseSectionId'] as String?,
                                studentId: claim['studentId'] as String?,
                                date: claim['date'] as String?,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Claim approved & attendance updated')),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                            ),
                            child: Text('APPROVE'),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// Student Dashboard
class StudentDashboard extends StatefulWidget {
  @override
  _StudentDashboardState createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  List<Map<String, dynamic>> _enrolledCourses = [];
  Map<String, Map<String, dynamic>> _courseStats = {}; // csId -> {percentage, present, total}
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  void _loadDashboardData() async {
    try {
      final studentId = FirebaseService.currentUser?['username'] ?? '';
      final enrolls = await FirebaseService.getEnrollmentsForStudent(studentId);

      final Map<String, Map<String, dynamic>> stats = {};
      for (var e in enrolls) {
        final csId = e['courseSectionId'] as String;
        final attendanceList = await FirebaseService.getAttendanceRecords(csId);

        int total = 0;
        int present = 0;
        for (var record in attendanceList) {
          final recordsMap = record['records'] as Map<dynamic, dynamic>?;
          if (recordsMap != null && recordsMap.containsKey(studentId)) {
            total++;
            final status = recordsMap[studentId];
            if (status == 'P' || status == 'L') {
              present++;
            }
          }
        }

        final percentage = total == 0 ? 100 : ((present / total) * 100).round();
        stats[csId] = {
          'percentage': percentage,
          'present': present,
          'total': total,
        };
      }

      setState(() {
        _enrolledCourses = enrolls;
        _courseStats = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading dashboard: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final studentName = FirebaseService.currentUser?['name'] ?? 'Student Name';
    final regNo = FirebaseService.currentUser?['regNo'] ?? 'Reg No';

    return Scaffold(
      appBar: AppBar(
        title: Text('Student Dashboard'),
        actions: [
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () {
              // Profile screen mock or simple alert
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Profile'),
                  content: Text('Name: $studentName\nReg No: $regNo\nRole: Student'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('OK'),
                    )
                  ],
                ),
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
                      studentName,
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    Text(
                      'Reg No: $regNo',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.check_circle),
              title: Text('View Attendance'),
              onTap: () async {
                Navigator.pop(context); // close drawer
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ViewAttendanceScreen(),
                  ),
                );
                _loadDashboardData(); // reload on return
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
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'My Courses',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16),
                  Expanded(
                    child: _enrolledCourses.isEmpty
                        ? Center(child: Text('You are not enrolled in any courses.'))
                        : ListView.builder(
                            itemCount: _enrolledCourses.length,
                            itemBuilder: (context, index) {
                              final course = _enrolledCourses[index];
                              final csId = course['courseSectionId'] as String;
                              final stat = _courseStats[csId] ?? {'percentage': 100, 'present': 0, 'total': 0};
                              
                              return Card(
                                elevation: 3,
                                margin: EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  leading: CircleAvatar(child: Text('${index + 1}')),
                                  title: Text(course['courseName'] ?? 'Course'),
                                  subtitle: Text('Teacher: ${course['teacherId']} • ${course['sectionName']}'),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${stat['percentage']}%',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text('${stat['present']}/${stat['total']} classes', style: TextStyle(fontSize: 10)),
                                    ],
                                  ),
                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => CourseAttendanceDetailScreen(
                                          courseSectionId: csId,
                                          courseName: course['courseName'] as String,
                                          sectionName: course['sectionName'] as String,
                                          teacherId: course['teacherId'] as String,
                                        ),
                                      ),
                                    );
                                    _loadDashboardData(); // reload on return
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
