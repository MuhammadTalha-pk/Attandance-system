import 'package:attandance_system/FirebaseService.dart';
import 'package:flutter/material.dart';

class MarkAttendanceScreen extends StatefulWidget {
  @override
  _MarkAttendanceScreenState createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  List<Map<String, dynamic>> _courseSections = [];
  List<Map<String, dynamic>> _students = [];
  String? _selectedCourseSectionId;
  Map<String, String> _attendanceStatus = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCourseSections();
  }

  void _loadCourseSections() async {
    try {
      final teacherId = FirebaseService.currentUser?['username'] ?? '';
      final csList = await FirebaseService.getCourseSectionsByTeacher(teacherId);
      setState(() {
        _courseSections = csList;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading course sections: $e')),
      );
    }
  }

  void _onSectionChanged(String? courseSectionId) async {
    if (courseSectionId == null) return;
    setState(() {
      _selectedCourseSectionId = courseSectionId;
      _isLoading = true;
      _students = [];
      _attendanceStatus = {};
    });

    try {
      final enrollments = await FirebaseService.getEnrollmentsForSection(courseSectionId);
      final Map<String, String> initialStatus = {};
      for (var e in enrollments) {
        initialStatus[e['studentId'] as String] = 'P'; // Default to Present
      }
      setState(() {
        _students = enrollments;
        _attendanceStatus = initialStatus;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading students: $e')),
      );
    }
  }

  void _saveAttendance() async {
    if (_selectedCourseSectionId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a course section')),
      );
      return;
    }
    if (_students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No students enrolled in this section')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final dateStr = DateTime.now().toString().split(' ')[0];
      await FirebaseService.saveAttendance(
        courseSectionId: _selectedCourseSectionId!,
        date: dateStr,
        records: _attendanceStatus,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Attendance marked successfully')),
      );
      Navigator.pop(context);
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving attendance: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mark Attendance')),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'Select Course Section',
                border: OutlineInputBorder(),
              ),
              value: _selectedCourseSectionId,
              items: _courseSections
                  .map((cs) => DropdownMenuItem(
                        value: cs['id'] as String,
                        child: Text('${cs['courseName']} - ${cs['sectionName']}'),
                      ))
                  .toList(),
              onChanged: _onSectionChanged,
            ),
            SizedBox(height: 16),
            Text(
              'Date: ${DateTime.now().toString().split(' ')[0]}',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Expanded(
              child: _selectedCourseSectionId == null
                  ? Center(child: Text('Please select a course section first.'))
                  : _isLoading
                      ? Center(child: CircularProgressIndicator())
                      : _students.isEmpty
                          ? Center(child: Text('No students enrolled.'))
                          : ListView.builder(
                              itemCount: _students.length,
                              itemBuilder: (context, index) {
                                final student = _students[index];
                                final studentId = student['studentId'] as String;
                                return Card(
                                  margin: EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundImage: FirebaseService.isMock
                                          ? null
                                          : const NetworkImage('https://via.placeholder.com/150'),
                                      child: FirebaseService.isMock ? const Icon(Icons.person) : null,
                                    ),
                                    title: Text(student['studentName'] ?? 'Student Name'),
                                    subtitle: Text('Reg No: ${student['studentRegNo'] ?? ''}'),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: Icon(
                                            Icons.check_circle,
                                            color: _attendanceStatus[studentId] == 'P'
                                                ? Colors.green
                                                : Colors.grey,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _attendanceStatus[studentId] = 'P';
                                            });
                                          },
                                        ),
                                        IconButton(
                                          icon: Icon(
                                            Icons.cancel,
                                            color: _attendanceStatus[studentId] == 'A'
                                                ? Colors.red
                                                : Colors.grey,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _attendanceStatus[studentId] = 'A';
                                            });
                                          },
                                        ),
                                        IconButton(
                                          icon: Icon(
                                            Icons.access_time,
                                            color: _attendanceStatus[studentId] == 'L'
                                                ? Colors.orange
                                                : Colors.grey,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _attendanceStatus[studentId] = 'L';
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading || _selectedCourseSectionId == null ? null : _saveAttendance,
                child: Text('SAVE ATTENDANCE'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
