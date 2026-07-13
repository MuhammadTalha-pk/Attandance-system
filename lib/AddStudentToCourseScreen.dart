import 'package:attandance_system/FirebaseService.dart';
import 'package:flutter/material.dart';

class AddStudentToCourseScreen extends StatefulWidget {
  @override
  _AddStudentToCourseScreenState createState() =>
      _AddStudentToCourseScreenState();
}

class _AddStudentToCourseScreenState extends State<AddStudentToCourseScreen> {
  List<Map<String, dynamic>> _courseSections = [];
  List<Map<String, dynamic>> _students = [];
  String? _selectedCourseSectionId;
  List<String> _selectedStudentIds = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    try {
      final teacherId = FirebaseService.currentUser?['username'] ?? '';
      final csList = await FirebaseService.getCourseSectionsByTeacher(teacherId);
      final studentsList = await FirebaseService.getStudents();
      setState(() {
        _courseSections = csList;
        _students = studentsList;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading data: $e')),
      );
    }
  }

  void _enrollStudents() async {
    if (_selectedCourseSectionId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a course section')),
      );
      return;
    }
    if (_selectedStudentIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select at least one student')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final List<Map<String, String>> studentsToEnroll = [];
      for (var sId in _selectedStudentIds) {
        final stud = _students.firstWhere((element) => element['username'] == sId);
        studentsToEnroll.add({
          'id': stud['username'] as String,
          'name': stud['name'] as String,
          'regNo': stud['regNo'] as String,
        });
      }

      await FirebaseService.enrollStudents(
        courseSectionId: _selectedCourseSectionId!,
        students: studentsToEnroll,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_selectedStudentIds.length} students enrolled successfully'),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error enrolling students: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Students to Course')),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                    onChanged: (value) {
                      setState(() {
                        _selectedCourseSectionId = value;
                      });
                    },
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Select Students:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Expanded(
                    child: _students.isEmpty
                        ? Center(child: Text('No students found.'))
                        : ListView.builder(
                            itemCount: _students.length,
                            itemBuilder: (context, index) {
                              final student = _students[index];
                              final studentId = student['username'] as String;
                              return CheckboxListTile(
                                secondary: CircleAvatar(
                                  backgroundImage: FirebaseService.isMock
                                      ? null
                                      : const NetworkImage('https://via.placeholder.com/150'),
                                  child: FirebaseService.isMock ? const Icon(Icons.person) : null,
                                ),
                                title: Text(student['name'] ?? 'Student Name'),
                                subtitle: Text('Reg No: ${student['regNo'] ?? ''}'),
                                value: _selectedStudentIds.contains(studentId),
                                onChanged: (bool? value) {
                                  setState(() {
                                    if (value == true) {
                                      _selectedStudentIds.add(studentId);
                                    } else {
                                      _selectedStudentIds.remove(studentId);
                                    }
                                  });
                                },
                              );
                            },
                          ),
                  ),
                  SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _enrollStudents,
                      child: Text('ENROLL STUDENTS'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
