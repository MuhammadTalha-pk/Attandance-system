// Widget tests for Attendance Management System
import 'package:attandance_system/AddCourseToSectionScreen.dart';
import 'package:attandance_system/AddStudentToCourseScreen.dart';
import 'package:attandance_system/AddTimetableScreen%20.dart';
import 'package:attandance_system/MarkAttendanceScreen.dart';
import 'package:attandance_system/NotificationsScreen.dart';
import 'package:attandance_system/TeacherDashboard.dart';
import 'package:attandance_system/ViewAttendanceScreen.dart';
import 'package:attandance_system/FirebaseService.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:attandance_system/main.dart';

void main() {
  group('Login Screen Tests', () {
    testWidgets('Login screen displays all required elements', (
      WidgetTester tester,
    ) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(AttendanceApp());

      // Verify that login screen elements are present
      expect(find.text('Attendance System'), findsOneWidget);
      expect(find.text('Select Role'), findsOneWidget);
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('LOGIN'), findsOneWidget);
      expect(find.byIcon(Icons.school), findsOneWidget);
    });

    testWidgets('Role dropdown shows Teacher and Student options', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(AttendanceApp());

      // Tap the dropdown
      await tester.tap(find.text('Teacher'));
      await tester.pumpAndSettle();

      // Verify dropdown items
      expect(find.text('Teacher'), findsWidgets);
      expect(find.text('Student'), findsOneWidget);
    });

    testWidgets('Login button navigates to Teacher Dashboard', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(AttendanceApp());

      // Enter credentials
      await tester.enterText(
        find.widgetWithText(TextField, 'Username'),
        'teacher1',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Password'),
        'password123',
      );

      // Tap login button
      await tester.tap(find.text('LOGIN'));
      await tester.pumpAndSettle();

      // Verify navigation to Teacher Dashboard
      expect(find.text('Teacher Dashboard'), findsOneWidget);
    });

    testWidgets('Login as Student navigates to Student Dashboard', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(AttendanceApp());

      // Select Student role
      await tester.tap(find.text('Teacher'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Student').last);
      await tester.pumpAndSettle();

      // Enter credentials
      await tester.enterText(
        find.widgetWithText(TextField, 'Username'),
        'student1',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Password'),
        'password123',
      );

      // Tap login button
      await tester.tap(find.text('LOGIN'));
      await tester.pumpAndSettle();

      // Verify navigation to Student Dashboard
      expect(find.text('Student Dashboard'), findsOneWidget);
    });
  });

  group('Teacher Dashboard Tests', () {
    testWidgets('Teacher Dashboard displays schedule', (
      WidgetTester tester,
    ) async {
      FirebaseService.currentUser = {
        'username': 'teacher1',
        'name': 'Dr. Alice Smith',
        'role': 'Teacher'
      };
      await tester.pumpWidget(MaterialApp(home: TeacherDashboard()));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      // Verify dashboard elements
      expect(find.textContaining('Today\'s Schedule'), findsOneWidget);
      expect(find.byIcon(Icons.notifications), findsOneWidget);
      expect(find.byType(Drawer), findsOneWidget);
    });

    testWidgets('Drawer contains all menu items', (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(home: TeacherDashboard()));

      // Open drawer
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      // Verify drawer items
      expect(find.text('Add Course to Section'), findsOneWidget);
      expect(find.text('Add Student to Course'), findsOneWidget);
      expect(find.text('Add Timetable'), findsOneWidget);
      expect(find.text('Mark Attendance'), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);
    });

    testWidgets('Notification icon navigates to notifications screen', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(MaterialApp(home: TeacherDashboard()));

      // Tap notification icon
      await tester.tap(find.byIcon(Icons.notifications));
      await tester.pumpAndSettle();

      // Verify navigation
      expect(find.text('Notifications'), findsOneWidget);
    });
  });

  group('Add Course to Section Tests', () {
    testWidgets('Add Course screen displays all required fields', (
      WidgetTester tester,
    ) async {
      FirebaseService.currentUser = {
        'username': 'teacher1',
        'name': 'Dr. Alice Smith',
        'role': 'Teacher'
      };
      await tester.pumpWidget(MaterialApp(home: AddCourseToSectionScreen()));
      await tester.pumpAndSettle();

      // Verify form elements
      expect(find.text('Add Course to Section'), findsOneWidget);
      expect(find.text('Select Course'), findsOneWidget);
      expect(find.text('Select Section'), findsOneWidget);
      expect(find.text('ADD COURSE'), findsOneWidget);
    });

    testWidgets('Add Course button shows success message', (
      WidgetTester tester,
    ) async {
      FirebaseService.currentUser = {
        'username': 'teacher1',
        'name': 'Dr. Alice Smith',
        'role': 'Teacher'
      };
      await tester.pumpWidget(MaterialApp(home: AddCourseToSectionScreen()));
      await tester.pumpAndSettle();

      // Select course and section from dropdowns
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Software Engineering').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownButtonFormField<String>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Section A').last);
      await tester.pumpAndSettle();

      // Tap add course button
      await tester.tap(find.text('ADD COURSE'));
      await tester.pump();

      // Verify snackbar message
      expect(find.text('Course added to section successfully'), findsOneWidget);
    });
  });

  group('Add Student to Course Tests', () {
    testWidgets('Add Student screen displays student list with checkboxes', (
      WidgetTester tester,
    ) async {
      FirebaseService.currentUser = {
        'username': 'teacher1',
        'name': 'Dr. Alice Smith',
        'role': 'Teacher'
      };
      await tester.pumpWidget(MaterialApp(home: AddStudentToCourseScreen()));
      await tester.pumpAndSettle();

      // Verify screen elements
      expect(find.text('Add Students to Course'), findsOneWidget);
      expect(find.text('Select Course Section'), findsOneWidget);
      expect(find.text('Select Students:'), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsWidgets);
      expect(find.text('ENROLL STUDENTS'), findsOneWidget);
    });

    testWidgets('Selecting students updates selection count', (
      WidgetTester tester,
    ) async {
      FirebaseService.currentUser = {
        'username': 'teacher1',
        'name': 'Dr. Alice Smith',
        'role': 'Teacher'
      };
      await tester.pumpWidget(MaterialApp(home: AddStudentToCourseScreen()));
      await tester.pumpAndSettle();

      // Select course section from dropdown first
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Software Engineering - Section A').last);
      await tester.pumpAndSettle();

      // Find and tap first checkbox
      final firstCheckbox = find.byType(CheckboxListTile).first;
      await tester.tap(firstCheckbox);
      await tester.pumpAndSettle();

      // Tap enroll button
      await tester.tap(find.text('ENROLL STUDENTS'));
      await tester.pump();

      // Verify snackbar shows count
      expect(find.textContaining('students enrolled'), findsOneWidget);
    });
  });

  group('Add Timetable Tests', () {
    testWidgets('Add Timetable screen has all input fields', (
      WidgetTester tester,
    ) async {
      FirebaseService.currentUser = {
        'username': 'teacher1',
        'name': 'Dr. Alice Smith',
        'role': 'Teacher'
      };
      await tester.pumpWidget(MaterialApp(home: AddTimetableScreen()));
      await tester.pumpAndSettle();

      // Verify form fields
      expect(find.text('Add Timetable'), findsOneWidget);
      expect(find.text('Select Course Section'), findsOneWidget);
      expect(find.text('Select Day'), findsOneWidget);
      expect(find.text('Time (e.g., 9:00 AM - 10:00 AM)'), findsOneWidget);
      expect(find.text('Venue'), findsOneWidget);
      expect(find.text('ADD TO TIMETABLE'), findsOneWidget);
    });

    testWidgets('Day dropdown shows all weekdays', (WidgetTester tester) async {
      FirebaseService.currentUser = {
        'username': 'teacher1',
        'name': 'Dr. Alice Smith',
        'role': 'Teacher'
      };
      await tester.pumpWidget(MaterialApp(home: AddTimetableScreen()));
      await tester.pumpAndSettle();

      // Find and tap the day dropdown
      final dayDropdown = find.widgetWithText(
        DropdownButtonFormField<String>,
        'Select Day',
      );
      await tester.tap(dayDropdown);
      await tester.pumpAndSettle();

      // Verify days are present
      expect(find.text('Monday'), findsWidgets);
      expect(find.text('Tuesday'), findsOneWidget);
      expect(find.text('Wednesday'), findsOneWidget);
      expect(find.text('Thursday'), findsOneWidget);
      expect(find.text('Friday'), findsOneWidget);
      expect(find.text('Saturday'), findsOneWidget);
    });
  });

  group('Mark Attendance Tests', () {
    testWidgets('Mark Attendance screen displays student list', (
      WidgetTester tester,
    ) async {
      FirebaseService.currentUser = {
        'username': 'teacher1',
        'name': 'Dr. Alice Smith',
        'role': 'Teacher'
      };
      await tester.pumpWidget(MaterialApp(home: MarkAttendanceScreen()));
      await tester.pumpAndSettle();

      // Verify screen elements
      expect(find.text('Mark Attendance'), findsOneWidget);
      expect(find.text('Select Course Section'), findsOneWidget);
      expect(find.textContaining('Date:'), findsOneWidget);
      expect(find.text('SAVE ATTENDANCE'), findsOneWidget);
    });

    testWidgets('Attendance buttons toggle status', (
      WidgetTester tester,
    ) async {
      FirebaseService.currentUser = {
        'username': 'teacher1',
        'name': 'Dr. Alice Smith',
        'role': 'Teacher'
      };
      await tester.pumpWidget(MaterialApp(home: MarkAttendanceScreen()));
      await tester.pumpAndSettle();

      // Select course section from dropdown to load students
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Software Engineering - Section A').last);
      await tester.pumpAndSettle();

      // Find present button (check_circle icon)
      final presentButton = find.byIcon(Icons.check_circle).first;
      await tester.tap(presentButton);
      await tester.pump();

      // Find absent button (cancel icon)
      final absentButton = find.byIcon(Icons.cancel).first;
      await tester.tap(absentButton);
      await tester.pump();

      // Find late button (access_time icon)
      final lateButton = find.byIcon(Icons.access_time).first;
      await tester.tap(lateButton);
      await tester.pump();

      // Verify no errors occurred
      expect(tester.takeException(), isNull);
    });
  });

  group('Student Dashboard Tests', () {
    testWidgets('Student Dashboard displays courses', (
      WidgetTester tester,
    ) async {
      FirebaseService.currentUser = {
        'username': 'student1',
        'name': 'John Doe',
        'regNo': '2021-CS-100',
        'role': 'Student'
      };
      await tester.pumpWidget(MaterialApp(home: StudentDashboard()));
      await tester.pumpAndSettle();

      // Open drawer to make Drawer active and visible
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      // Verify dashboard elements
      expect(find.text('Student Dashboard'), findsOneWidget);
      expect(find.text('My Courses'), findsOneWidget);
      expect(find.byType(Drawer), findsOneWidget);
    });

    testWidgets('Student drawer has View Attendance option', (
      WidgetTester tester,
    ) async {
      FirebaseService.currentUser = {
        'username': 'student1',
        'name': 'John Doe',
        'regNo': '2021-CS-100',
        'role': 'Student'
      };
      await tester.pumpWidget(MaterialApp(home: StudentDashboard()));
      await tester.pumpAndSettle();

      // Open drawer
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      // Verify drawer items
      expect(find.text('View Attendance'), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);
    });
  });

  group('View Attendance Tests', () {
    testWidgets('View Attendance screen displays course list', (
      WidgetTester tester,
    ) async {
      FirebaseService.currentUser = {
        'username': 'student1',
        'name': 'John Doe',
        'regNo': '2021-CS-100',
        'role': 'Student'
      };
      await tester.pumpWidget(MaterialApp(home: ViewAttendanceScreen()));
      await tester.pumpAndSettle();

      // Verify screen elements
      expect(find.text('My Attendance'), findsOneWidget);
      expect(find.byType(Card), findsWidgets);
    });
  });

  group('Course Attendance Detail Tests', () {
    testWidgets('Course detail shows attendance records', (
      WidgetTester tester,
    ) async {
      FirebaseService.currentUser = {
        'username': 'student1',
        'name': 'John Doe',
        'regNo': '2021-CS-100',
        'role': 'Student'
      };
      await tester.pumpWidget(
        MaterialApp(
          home: CourseAttendanceDetailScreen(
            courseSectionId: 'CS101_SecA',
            courseName: 'Software Engineering',
            sectionName: 'Section A',
            teacherId: 'teacher1',
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify screen elements
      expect(find.text('Software Engineering Details'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsWidgets);
      expect(find.text('CLAIM'), findsWidgets);
    });

    testWidgets('Claim button opens dialog', (WidgetTester tester) async {
      FirebaseService.currentUser = {
        'username': 'student1',
        'name': 'John Doe',
        'regNo': '2021-CS-100',
        'role': 'Student'
      };
      await tester.pumpWidget(
        MaterialApp(
          home: CourseAttendanceDetailScreen(
            courseSectionId: 'CS101_SecA',
            courseName: 'Software Engineering',
            sectionName: 'Section A',
            teacherId: 'teacher1',
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap first CLAIM button
      await tester.tap(find.text('CLAIM').first);
      await tester.pumpAndSettle();

      // Verify dialog appears
      expect(find.text('Claim Attendance'), findsOneWidget);
      expect(find.text('Enter reason for claim...'), findsOneWidget);
      expect(find.text('CANCEL'), findsOneWidget);
      expect(find.text('SUBMIT'), findsOneWidget);
    });

    testWidgets('Submitting claim shows success message', (
      WidgetTester tester,
    ) async {
      FirebaseService.currentUser = {
        'username': 'student1',
        'name': 'John Doe',
        'regNo': '2021-CS-100',
        'role': 'Student'
      };
      await tester.pumpWidget(
        MaterialApp(
          home: CourseAttendanceDetailScreen(
            courseSectionId: 'CS101_SecA',
            courseName: 'Software Engineering',
            sectionName: 'Section A',
            teacherId: 'teacher1',
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open claim dialog
      await tester.tap(find.text('CLAIM').first);
      await tester.pumpAndSettle();

      // Enter reason
      await tester.enterText(
        find.widgetWithText(TextField, 'Enter reason for claim...'),
        'I was present but marked absent',
      );

      // Submit claim
      await tester.tap(find.text('SUBMIT'));
      await tester.pumpAndSettle();

      // Verify success message
      expect(find.text('Claim submitted successfully'), findsOneWidget);
    });
  });

  group('Notifications Tests', () {
    testWidgets('Notifications screen displays notification list', (
      WidgetTester tester,
    ) async {
      FirebaseService.currentUser = {
        'username': 'teacher1',
        'name': 'Dr. Alice Smith',
        'role': 'Teacher'
      };
      await tester.pumpWidget(MaterialApp(home: NotificationsScreen()));
      await tester.pumpAndSettle();

      // Verify screen elements
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.byType(Card), findsWidgets);
      expect(find.byIcon(Icons.notification_important), findsWidgets);
    });
  });
}
