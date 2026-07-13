import 'package:attandance_system/FirebaseService.dart';
import 'package:flutter/material.dart';

class AddCourseToSectionScreen extends StatefulWidget {
  @override
  _AddCourseToSectionScreenState createState() =>
      _AddCourseToSectionScreenState();
}

class _AddCourseToSectionScreenState extends State<AddCourseToSectionScreen> {
  List<Map<String, dynamic>> _courses = [];
  List<Map<String, dynamic>> _sections = [];
  String? _selectedCourseId;
  String? _selectedSectionId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    try {
      final coursesData = await FirebaseService.getCourses();
      final sectionsData = await FirebaseService.getSections();
      setState(() {
        _courses = coursesData;
        _sections = sectionsData;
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

  void _addCourseToSection() async {
    if (_selectedCourseId == null || _selectedSectionId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select course and section')),
      );
      return;
    }

    final course = _courses.firstWhere((c) => c['id'] == _selectedCourseId);
    final section = _sections.firstWhere((s) => s['id'] == _selectedSectionId);
    final teacherId = FirebaseService.currentUser?['username'] ?? '';

    setState(() {
      _isLoading = true;
    });

    try {
      await FirebaseService.addCourseToSection(
        courseId: course['id'],
        courseName: course['name'],
        sectionId: section['id'],
        sectionName: section['name'],
        teacherId: teacherId,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Course added to section successfully'),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving course section: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Course to Section')),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(16.0),
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Select Course',
                      border: OutlineInputBorder(),
                    ),
                    value: _selectedCourseId,
                    items: _courses
                        .map(
                          (course) => DropdownMenuItem(
                            value: course['id'] as String,
                            child: Text(course['name'] as String),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCourseId = value;
                      });
                    },
                  ),
                  SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Select Section',
                      border: OutlineInputBorder(),
                    ),
                    value: _selectedSectionId,
                    items: _sections
                        .map(
                          (section) => DropdownMenuItem(
                            value: section['id'] as String,
                            child: Text(section['name'] as String),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedSectionId = value;
                      });
                    },
                  ),
                  SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _addCourseToSection,
                      child: Text('ADD COURSE'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
