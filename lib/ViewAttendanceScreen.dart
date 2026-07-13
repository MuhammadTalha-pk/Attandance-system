import 'package:attandance_system/FirebaseService.dart';
import 'package:flutter/material.dart';

class ViewAttendanceScreen extends StatefulWidget {
  @override
  _ViewAttendanceScreenState createState() => _ViewAttendanceScreenState();
}

class _ViewAttendanceScreenState extends State<ViewAttendanceScreen> {
  List<Map<String, dynamic>> _enrolledCourses = [];
  Map<String, Map<String, dynamic>> _courseStats = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAttendanceData();
  }

  void _loadAttendanceData() async {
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
        SnackBar(content: Text('Error loading attendance data: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('My Attendance')),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _enrolledCourses.isEmpty
              ? Center(child: Text('You are not enrolled in any courses.'))
              : ListView.builder(
                  itemCount: _enrolledCourses.length,
                  itemBuilder: (context, index) {
                    final course = _enrolledCourses[index];
                    final csId = course['courseSectionId'] as String;
                    final stat = _courseStats[csId] ?? {'percentage': 100, 'present': 0, 'total': 0};

                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        title: Text(course['courseName'] ?? 'Course'),
                        subtitle: Text(course['sectionName'] ?? 'Section'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${stat['percentage']}%',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            Text('${stat['present']}/${stat['total']} classes', style: TextStyle(fontSize: 12)),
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
                          _loadAttendanceData(); // reload stats on return
                        },
                      ),
                    );
                  },
                ),
    );
  }
}

// Course Attendance Detail Screen
class CourseAttendanceDetailScreen extends StatefulWidget {
  final String courseSectionId;
  final String courseName;
  final String sectionName;
  final String teacherId;

  const CourseAttendanceDetailScreen({
    Key? key,
    required this.courseSectionId,
    required this.courseName,
    required this.sectionName,
    required this.teacherId,
  }) : super(key: key);

  @override
  _CourseAttendanceDetailScreenState createState() => _CourseAttendanceDetailScreenState();
}

class _CourseAttendanceDetailScreenState extends State<CourseAttendanceDetailScreen> {
  List<Map<String, dynamic>> _attendanceRecords = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  void _loadRecords() async {
    try {
      final records = await FirebaseService.getAttendanceRecords(widget.courseSectionId);
      // Sort by date descending
      records.sort((a, b) => (b['date'] as String).compareTo(a['date'] as String));
      setState(() {
        _attendanceRecords = records;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading attendance details: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final studentId = FirebaseService.currentUser?['username'] ?? '';

    return Scaffold(
      appBar: AppBar(title: Text('${widget.courseName} Details')),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _attendanceRecords.isEmpty
              ? Center(child: Text('No attendance records found for this course.'))
              : StreamBuilder<List<Map<String, dynamic>>>(
                  stream: FirebaseService.getClaimsStreamForStudent(studentId, widget.courseSectionId),
                  builder: (context, snapshot) {
                    final claims = snapshot.data ?? [];

                    return ListView.builder(
                      padding: EdgeInsets.all(16),
                      itemCount: _attendanceRecords.length,
                      itemBuilder: (context, index) {
                        final record = _attendanceRecords[index];
                        final dateStr = record['date'] as String;
                        final recordsMap = record['records'] as Map<dynamic, dynamic>? ?? {};
                        final status = recordsMap[studentId] ?? 'A'; // default to Absent if not specified

                        bool isPresent = status == 'P' || status == 'L';
                        String statusText = status == 'P'
                            ? 'Present'
                            : (status == 'L' ? 'Late' : 'Absent');

                        // Find matching claim
                        final matchingClaim = claims.firstWhere(
                          (c) => c['date'] == dateStr,
                          orElse: () => {},
                        );

                        Widget trailingWidget;
                        if (isPresent) {
                          trailingWidget = SizedBox.shrink();
                        } else if (matchingClaim.isNotEmpty) {
                          final cStatus = matchingClaim['status'] ?? 'Pending';
                          Color badgeColor = Colors.orange;
                          if (cStatus == 'Approved') badgeColor = Colors.green;
                          if (cStatus == 'Rejected') badgeColor = Colors.red;

                          trailingWidget = Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: badgeColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              cStatus,
                              style: TextStyle(color: badgeColor, fontWeight: FontWeight.bold),
                            ),
                          );
                        } else {
                          trailingWidget = TextButton(
                            onPressed: () {
                              _showClaimDialog(context, dateStr);
                            },
                            child: Text('CLAIM'),
                          );
                        }

                        return Card(
                          margin: EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: Icon(
                              isPresent ? (status == 'L' ? Icons.access_time : Icons.check_circle) : Icons.cancel,
                              color: status == 'P' ? Colors.green : (status == 'L' ? Colors.orange : Colors.red),
                              size: 32,
                            ),
                            title: Text('Date: $dateStr'),
                            subtitle: Text(statusText),
                            trailing: trailingWidget,
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }

  void _showClaimDialog(BuildContext context, String dateStr) {
    final _reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Claim Attendance'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Date: $dateStr', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 12),
            TextField(
              controller: _reasonController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Enter reason for claim...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () async {
              final reason = _reasonController.text.trim();
              if (reason.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Please enter a reason')),
                );
                return;
              }

              Navigator.pop(context); // Close dialog

              setState(() {
                _isLoading = true;
              });

              try {
                final studentId = FirebaseService.currentUser?['username'] ?? '';
                final studentName = FirebaseService.currentUser?['name'] ?? 'Student Name';
                final studentRegNo = FirebaseService.currentUser?['regNo'] ?? 'Reg No';

                await FirebaseService.submitClaim(
                  studentId: studentId,
                  studentName: studentName,
                  studentRegNo: studentRegNo,
                  courseSectionId: widget.courseSectionId,
                  courseName: widget.courseName,
                  sectionName: widget.sectionName,
                  date: dateStr,
                  reason: reason,
                  teacherId: widget.teacherId,
                );

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Claim submitted successfully')),
                );
                _loadRecords(); // reload to show updated state
              } catch (e) {
                setState(() {
                  _isLoading = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error submitting claim: $e')),
                );
              }
            },
            child: Text('SUBMIT'),
          ),
        ],
      ),
    );
  }
}
