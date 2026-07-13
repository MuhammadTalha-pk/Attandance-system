import 'package:attandance_system/FirebaseService.dart';
import 'package:flutter/material.dart';

class AddTimetableScreen extends StatefulWidget {
  const AddTimetableScreen({super.key});

  @override
  _AddTimetableScreenState createState() => _AddTimetableScreenState();
}

class _AddTimetableScreenState extends State<AddTimetableScreen> {
  final _timeController = TextEditingController();
  final _venueController = TextEditingController();
  List<Map<String, dynamic>> _courseSections = [];
  String? _selectedCourseSectionId;
  String? _selectedDay;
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

  void _addTimetable() async {
    if (_selectedCourseSectionId == null ||
        _selectedDay == null ||
        _timeController.text.trim().isEmpty ||
        _venueController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final cs = _courseSections.firstWhere((element) => element['id'] == _selectedCourseSectionId);
      final teacherId = FirebaseService.currentUser?['username'] ?? '';

      await FirebaseService.addTimetable(
        courseSectionId: cs['id'] as String,
        courseName: cs['courseName'] as String,
        sectionName: cs['sectionName'] as String,
        day: _selectedDay!,
        time: _timeController.text.trim(),
        venue: _venueController.text.trim(),
        teacherId: teacherId,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Timetable added successfully')),
      );
      Navigator.pop(context);
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving timetable: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Timetable')),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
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
                    onChanged: (value) {
                      setState(() {
                        _selectedCourseSectionId = value;
                      });
                    },
                  ),
                  SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Select Day',
                      border: OutlineInputBorder(),
                    ),
                    value: _selectedDay,
                    items: [
                      'Monday',
                      'Tuesday',
                      'Wednesday',
                      'Thursday',
                      'Friday',
                      'Saturday',
                    ]
                        .map(
                          (day) => DropdownMenuItem(value: day, child: Text(day)),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedDay = value;
                      });
                    },
                  ),
                  SizedBox(height: 16),
                  TextField(
                    controller: _timeController,
                    decoration: InputDecoration(
                      labelText: 'Time (e.g., 9:00 AM - 10:00 AM)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.access_time),
                    ),
                  ),
                  SizedBox(height: 16),
                  TextField(
                    controller: _venueController,
                    decoration: InputDecoration(
                      labelText: 'Venue',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.location_on),
                    ),
                  ),
                  SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _addTimetable,
                      child: Text('ADD TO TIMETABLE'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
