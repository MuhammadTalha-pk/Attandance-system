import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Global Session State
  static Map<String, dynamic>? currentUser;

  static bool get _useMock {
    try {
      return Firebase.apps.isEmpty;
    } catch (_) {
      return true;
    }
  }

  static bool get isMock => _useMock;

  /// Check if database is empty and seed it with initial data if needed.
  static Future<void> seedDatabaseIfNeeded() async {
    if (_useMock) {
      debugPrint("Using Mock fallback - seeding skipped");
      return;
    }

    try {
      final userSnapshot = await _db.collection('users').limit(1).get();
      if (userSnapshot.docs.isNotEmpty) {
        debugPrint("Database already has data. Skipping seeding.");
        return;
      }

      debugPrint("Database is empty. Starting seeding process...");

      // Write batch for atomic seeding
      final batch = _db.batch();

      // 1. Seed Users
      final List<Map<String, dynamic>> initialUsers = [
        {
          'id': 'teacher1',
          'username': 'teacher1',
          'password': 'password123',
          'name': 'Dr. Alice Smith',
          'role': 'Teacher',
        },
        {
          'id': 'teacher2',
          'username': 'teacher2',
          'password': 'password123',
          'name': 'Prof. Bob Jones',
          'role': 'Teacher',
        },
        {
          'id': 'student1',
          'username': 'student1',
          'password': 'password123',
          'name': 'John Doe',
          'role': 'Student',
          'regNo': '2021-CS-100',
        },
        {
          'id': 'student2',
          'username': 'student2',
          'password': 'password123',
          'name': 'Jane Smith',
          'role': 'Student',
          'regNo': '2021-CS-101',
        },
        {
          'id': 'student3',
          'username': 'student3',
          'password': 'password123',
          'name': 'Sam Wilson',
          'role': 'Student',
          'regNo': '2021-CS-102',
        },
        {
          'id': 'student4',
          'username': 'student4',
          'password': 'password123',
          'name': 'Emma Watson',
          'role': 'Student',
          'regNo': '2021-CS-103',
        },
        {
          'id': 'student5',
          'username': 'student5',
          'password': 'password123',
          'name': 'Bruce Banner',
          'role': 'Student',
          'regNo': '2021-CS-104',
        },
      ];

      for (var u in initialUsers) {
        batch.set(_db.collection('users').doc(u['id']), u);
      }

      // 2. Seed Courses
      final List<Map<String, dynamic>> initialCourses = [
        {'id': 'CS101', 'name': 'Software Engineering', 'code': 'SE-302'},
        {'id': 'CS102', 'name': 'Database Systems', 'code': 'DB-301'},
        {'id': 'CS103', 'name': 'Computer Networks', 'code': 'CN-303'},
      ];

      for (var c in initialCourses) {
        batch.set(_db.collection('courses').doc(c['id']), c);
      }

      // 3. Seed Sections
      final List<Map<String, dynamic>> initialSections = [
        {'id': 'SecA', 'name': 'Section A'},
        {'id': 'SecB', 'name': 'Section B'},
        {'id': 'SecC', 'name': 'Section C'},
      ];

      for (var s in initialSections) {
        batch.set(_db.collection('sections').doc(s['id']), s);
      }

      // 4. Seed Course Sections (Teacher mapping)
      final List<Map<String, dynamic>> courseSections = [
        {
          'id': 'CS101_SecA',
          'courseId': 'CS101',
          'courseName': 'Software Engineering',
          'sectionId': 'SecA',
          'sectionName': 'Section A',
          'teacherId': 'teacher1',
        },
        {
          'id': 'CS102_SecB',
          'courseId': 'CS102',
          'courseName': 'Database Systems',
          'sectionId': 'SecB',
          'sectionName': 'Section B',
          'teacherId': 'teacher1',
        },
        {
          'id': 'CS103_SecA',
          'courseId': 'CS103',
          'courseName': 'Computer Networks',
          'sectionId': 'SecA',
          'sectionName': 'Section A',
          'teacherId': 'teacher2',
        },
      ];

      for (var cs in courseSections) {
        batch.set(_db.collection('course_sections').doc(cs['id']), cs);
      }

      // 5. Seed Enrollments
      final List<Map<String, dynamic>> enrollments = [
        {
          'id': 'student1_CS101_SecA',
          'studentId': 'student1',
          'studentName': 'John Doe',
          'studentRegNo': '2021-CS-100',
          'courseSectionId': 'CS101_SecA',
        },
        {
          'id': 'student2_CS101_SecA',
          'studentId': 'student2',
          'studentName': 'Jane Smith',
          'studentRegNo': '2021-CS-101',
          'courseSectionId': 'CS101_SecA',
        },
        {
          'id': 'student3_CS101_SecA',
          'studentId': 'student3',
          'studentName': 'Sam Wilson',
          'studentRegNo': '2021-CS-102',
          'courseSectionId': 'CS101_SecA',
        },
        {
          'id': 'student1_CS102_SecB',
          'studentId': 'student1',
          'studentName': 'John Doe',
          'studentRegNo': '2021-CS-100',
          'courseSectionId': 'CS102_SecB',
        },
        {
          'id': 'student2_CS102_SecB',
          'studentId': 'student2',
          'studentName': 'Jane Smith',
          'studentRegNo': '2021-CS-101',
          'courseSectionId': 'CS102_SecB',
        },
        {
          'id': 'student4_CS103_SecA',
          'studentId': 'student4',
          'studentName': 'Emma Watson',
          'studentRegNo': '2021-CS-103',
          'courseSectionId': 'CS103_SecA',
        },
        {
          'id': 'student5_CS103_SecA',
          'studentId': 'student5',
          'studentName': 'Bruce Banner',
          'studentRegNo': '2021-CS-104',
          'courseSectionId': 'CS103_SecA',
        },
      ];

      for (var e in enrollments) {
        batch.set(_db.collection('enrollments').doc(e['id']), e);
      }

      // 6. Seed Timetable
      final List<Map<String, dynamic>> timetable = [
        {
          'courseSectionId': 'CS101_SecA',
          'courseName': 'Software Engineering',
          'sectionName': 'Section A',
          'day': 'Monday',
          'time': '9:00 AM - 10:00 AM',
          'venue': 'Room 101',
          'teacherId': 'teacher1',
        },
        {
          'courseSectionId': 'CS102_SecB',
          'courseName': 'Database Systems',
          'sectionName': 'Section B',
          'day': 'Wednesday',
          'time': '11:00 AM - 12:00 PM',
          'venue': 'Room 202',
          'teacherId': 'teacher1',
        },
        {
          'courseSectionId': 'CS103_SecA',
          'courseName': 'Computer Networks',
          'sectionName': 'Section A',
          'day': 'Tuesday',
          'time': '10:00 AM - 11:00 AM',
          'venue': 'Room 103',
          'teacherId': 'teacher2',
        },
      ];

      for (var t in timetable) {
        final docRef = _db.collection('timetable').doc();
        batch.set(docRef, t);
      }

      // 7. Seed sample attendance for CS101_SecA on yesterday
      final yesterday = DateTime.now().subtract(const Duration(days: 1)).toString().split(' ')[0];
      batch.set(
        _db.collection('attendance').doc('CS101_SecA_$yesterday'),
        {
          'courseSectionId': 'CS101_SecA',
          'date': yesterday,
          'records': {
            'student1': 'P',
            'student2': 'A',
            'student3': 'P',
          },
          'timestamp': FieldValue.serverTimestamp(),
        },
      );

      await batch.commit();
      debugPrint("Database seeding completed successfully!");
    } catch (e) {
      debugPrint("Error seeding database: $e");
    }
  }

  // --- Auth Actions ---

  static Future<Map<String, dynamic>?> signIn(
    String username,
    String password,
    String role,
  ) async {
    if (_useMock) {
      // Mock Login Fallback
      if (password == 'password123') {
        if (role == 'Teacher' && (username == 'teacher1' || username == 'teacher2')) {
          final mockUser = {
            'id': username,
            'username': username,
            'password': password,
            'name': username == 'teacher1' ? 'Dr. Alice Smith' : 'Prof. Bob Jones',
            'role': 'Teacher',
          };
          currentUser = mockUser;
          return mockUser;
        } else if (role == 'Student' && username.startsWith('student')) {
          final num = username.replaceAll('student', '');
          final mockUser = {
            'id': username,
            'username': username,
            'password': password,
            'name': 'Student $num',
            'role': 'Student',
            'regNo': '2021-CS-10$num',
          };
          currentUser = mockUser;
          return mockUser;
        }
      }
      return null;
    }

    try {
      final doc = await _db.collection('users').doc(username).get();
      if (doc.exists) {
        final data = doc.data();
        if (data != null &&
            data['password'] == password &&
            data['role'] == role) {
          currentUser = data;
          return data;
        }
      }
    } catch (e) {
      debugPrint("Error in signIn: $e");
    }
    return null;
  }

  static void signOut() {
    currentUser = null;
  }

  // --- Course & Section Management ---

  static Future<List<Map<String, dynamic>>> getCourses() async {
    if (_useMock) {
      return [
        {'id': 'CS101', 'name': 'Software Engineering', 'code': 'SE-302'},
        {'id': 'CS102', 'name': 'Database Systems', 'code': 'DB-301'},
        {'id': 'CS103', 'name': 'Computer Networks', 'code': 'CN-303'},
      ];
    }
    final snap = await _db.collection('courses').get();
    return snap.docs.map((doc) => doc.data()).toList();
  }

  static Future<List<Map<String, dynamic>>> getSections() async {
    if (_useMock) {
      return [
        {'id': 'SecA', 'name': 'Section A'},
        {'id': 'SecB', 'name': 'Section B'},
        {'id': 'SecC', 'name': 'Section C'},
      ];
    }
    final snap = await _db.collection('sections').get();
    return snap.docs.map((doc) => doc.data()).toList();
  }

  static Future<List<Map<String, dynamic>>> getCourseSectionsByTeacher(
    String teacherId,
  ) async {
    if (_useMock) {
      return [
        {
          'id': 'CS101_SecA',
          'courseId': 'CS101',
          'courseName': 'Software Engineering',
          'sectionId': 'SecA',
          'sectionName': 'Section A',
          'teacherId': teacherId,
        },
        {
          'id': 'CS102_SecB',
          'courseId': 'CS102',
          'courseName': 'Database Systems',
          'sectionId': 'SecB',
          'sectionName': 'Section B',
          'teacherId': teacherId,
        }
      ];
    }
    final snap = await _db
        .collection('course_sections')
        .where('teacherId', isEqualTo: teacherId)
        .get();
    return snap.docs.map((doc) => doc.data()).toList();
  }

  static Future<void> addCourseToSection({
    required String courseId,
    required String courseName,
    required String sectionId,
    required String sectionName,
    required String teacherId,
  }) async {
    if (_useMock) return;
    final id = '${courseId}_$sectionId';
    await _db.collection('course_sections').doc(id).set({
      'id': id,
      'courseId': courseId,
      'courseName': courseName,
      'sectionId': sectionId,
      'sectionName': sectionName,
      'teacherId': teacherId,
    });
  }

  // --- Student Enrollment ---

  static Future<List<Map<String, dynamic>>> getStudents() async {
    if (_useMock) {
      return [
        {'username': 'student1', 'name': 'John Doe', 'regNo': '2021-CS-100', 'role': 'Student'},
        {'username': 'student2', 'name': 'Jane Smith', 'regNo': '2021-CS-101', 'role': 'Student'},
        {'username': 'student3', 'name': 'Sam Wilson', 'regNo': '2021-CS-102', 'role': 'Student'},
        {'username': 'student4', 'name': 'Emma Watson', 'regNo': '2021-CS-103', 'role': 'Student'},
        {'username': 'student5', 'name': 'Bruce Banner', 'regNo': '2021-CS-104', 'role': 'Student'},
      ];
    }
    final snap = await _db
        .collection('users')
        .where('role', isEqualTo: 'Student')
        .get();
    return snap.docs.map((doc) => doc.data()).toList();
  }

  static Future<void> enrollStudents({
    required String courseSectionId,
    required List<Map<String, String>> students,
  }) async {
    if (_useMock) return;
    final batch = _db.batch();
    for (var s in students) {
      final studentId = s['id']!;
      final id = '${studentId}_$courseSectionId';
      batch.set(
        _db.collection('enrollments').doc(id),
        {
          'id': id,
          'studentId': studentId,
          'studentName': s['name']!,
          'studentRegNo': s['regNo']!,
          'courseSectionId': courseSectionId,
        },
      );
    }
    await batch.commit();
  }

  static Future<List<Map<String, dynamic>>> getEnrollmentsForSection(
    String courseSectionId,
  ) async {
    if (_useMock) {
      return [
        {
          'id': 'student1_$courseSectionId',
          'studentId': 'student1',
          'studentName': 'John Doe',
          'studentRegNo': '2021-CS-100',
          'courseSectionId': courseSectionId,
        },
        {
          'id': 'student2_$courseSectionId',
          'studentId': 'student2',
          'studentName': 'Jane Smith',
          'studentRegNo': '2021-CS-101',
          'courseSectionId': courseSectionId,
        },
        {
          'id': 'student3_$courseSectionId',
          'studentId': 'student3',
          'studentName': 'Sam Wilson',
          'studentRegNo': '2021-CS-102',
          'courseSectionId': courseSectionId,
        },
      ];
    }
    final snap = await _db
        .collection('enrollments')
        .where('courseSectionId', isEqualTo: courseSectionId)
        .get();
    return snap.docs.map((doc) => doc.data()).toList();
  }

  // --- Timetable Actions ---

  static Future<void> addTimetable({
    required String courseSectionId,
    required String courseName,
    required String sectionName,
    required String day,
    required String time,
    required String venue,
    required String teacherId,
  }) async {
    if (_useMock) return;
    await _db.collection('timetable').add({
      'courseSectionId': courseSectionId,
      'courseName': courseName,
      'sectionName': sectionName,
      'day': day,
      'time': time,
      'venue': venue,
      'teacherId': teacherId,
    });
  }

  static Future<List<Map<String, dynamic>>> getTimetableForTeacher(
    String teacherId,
    String day,
  ) async {
    if (_useMock) {
      return [
        {
          'courseSectionId': 'CS101_SecA',
          'courseName': 'Software Engineering',
          'sectionName': 'Section A',
          'day': day,
          'time': '9:00 AM - 10:00 AM',
          'venue': 'Room 101',
          'teacherId': teacherId,
        },
        {
          'courseSectionId': 'CS102_SecB',
          'courseName': 'Database Systems',
          'sectionName': 'Section B',
          'day': day,
          'time': '11:00 AM - 12:00 PM',
          'venue': 'Room 202',
          'teacherId': teacherId,
        }
      ];
    }
    final snap = await _db
        .collection('timetable')
        .where('teacherId', isEqualTo: teacherId)
        .where('day', isEqualTo: day)
        .get();
    return snap.docs.map((doc) => doc.data()).toList();
  }

  // --- Attendance Marking ---

  static Future<void> saveAttendance({
    required String courseSectionId,
    required String date,
    required Map<String, String> records,
  }) async {
    if (_useMock) return;
    final id = '${courseSectionId}_$date';
    await _db.collection('attendance').doc(id).set({
      'courseSectionId': courseSectionId,
      'date': date,
      'records': records,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  static Future<List<Map<String, dynamic>>> getAttendanceRecords(
    String courseSectionId,
  ) async {
    if (_useMock) {
      final yesterday = DateTime.now().subtract(const Duration(days: 1)).toString().split(' ')[0];
      final dayBefore = DateTime.now().subtract(const Duration(days: 2)).toString().split(' ')[0];
      return [
        {
          'courseSectionId': courseSectionId,
          'date': yesterday,
          'records': {
            'student1': 'P',
            'student2': 'A',
            'student3': 'P',
          },
        },
        {
          'courseSectionId': courseSectionId,
          'date': dayBefore,
          'records': {
            'student1': 'A',
            'student2': 'P',
            'student3': 'A',
          },
        }
      ];
    }
    final snap = await _db
        .collection('attendance')
        .where('courseSectionId', isEqualTo: courseSectionId)
        .get();
    return snap.docs.map((doc) => doc.data()).toList();
  }

  // --- Student Dashboard & View Attendance ---

  static Future<List<Map<String, dynamic>>> getEnrollmentsForStudent(
    String studentId,
  ) async {
    if (_useMock) {
      return [
        {
          'courseSectionId': 'CS101_SecA',
          'courseName': 'Software Engineering',
          'sectionName': 'Section A',
          'teacherId': 'teacher1',
        },
        {
          'courseSectionId': 'CS102_SecB',
          'courseName': 'Database Systems',
          'sectionName': 'Section B',
          'teacherId': 'teacher1',
        }
      ];
    }

    final enrollSnap = await _db
        .collection('enrollments')
        .where('studentId', isEqualTo: studentId)
        .get();

    final List<Map<String, dynamic>> results = [];
    for (var doc in enrollSnap.docs) {
      final enrollment = doc.data();
      final csId = enrollment['courseSectionId'] as String;

      // Get Course Section details
      final csDoc = await _db.collection('course_sections').doc(csId).get();
      if (csDoc.exists) {
        final csData = csDoc.data()!;
        results.add({
          'courseSectionId': csId,
          'courseName': csData['courseName'],
          'sectionName': csData['sectionName'],
          'teacherId': csData['teacherId'],
        });
      }
    }
    return results;
  }

  // --- Claim Requests ---

  static Future<void> submitClaim({
    required String studentId,
    required String studentName,
    required String studentRegNo,
    required String courseSectionId,
    required String courseName,
    required String sectionName,
    required String date,
    required String reason,
    required String teacherId,
  }) async {
    if (_useMock) return;
    await _db.collection('claims').add({
      'studentId': studentId,
      'studentName': studentName,
      'studentRegNo': studentRegNo,
      'courseSectionId': courseSectionId,
      'courseName': courseName,
      'sectionName': sectionName,
      'date': date,
      'reason': reason,
      'status': 'Pending',
      'teacherId': teacherId,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  static Stream<List<Map<String, dynamic>>> getClaimsStreamForTeacher(
    String teacherId,
  ) {
    if (_useMock) {
      final yesterday = DateTime.now().subtract(const Duration(days: 1)).toString().split(' ')[0];
      return Stream.value([
        {
          'id': 'claim1',
          'studentId': 'student2',
          'studentName': 'Jane Smith',
          'studentRegNo': '2021-CS-101',
          'courseSectionId': 'CS101_SecA',
          'courseName': 'Software Engineering',
          'sectionName': 'Section A',
          'date': yesterday,
          'reason': 'Medical checkup',
          'status': 'Pending',
          'teacherId': teacherId,
        }
      ]);
    }
    return _db
        .collection('claims')
        .where('teacherId', isEqualTo: teacherId)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) {
              final data = doc.data();
              data['id'] = doc.id;
              return data;
            })
            .toList());
  }

  static Stream<List<Map<String, dynamic>>> getClaimsStreamForStudent(
    String studentId,
    String courseSectionId,
  ) {
    if (_useMock) {
      final yesterday = DateTime.now().subtract(const Duration(days: 1)).toString().split(' ')[0];
      return Stream.value([
        {
          'id': 'claim1',
          'studentId': studentId,
          'studentName': 'Jane Smith',
          'studentRegNo': '2021-CS-101',
          'courseSectionId': courseSectionId,
          'courseName': 'Software Engineering',
          'sectionName': 'Section A',
          'date': yesterday,
          'reason': 'Medical checkup',
          'status': 'Pending',
        }
      ]);
    }
    return _db
        .collection('claims')
        .where('studentId', isEqualTo: studentId)
        .where('courseSectionId', isEqualTo: courseSectionId)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => doc.data()).toList());
  }

  static Future<void> updateClaimStatus({
    required String claimId,
    required String status,
    String? courseSectionId,
    String? studentId,
    String? date,
  }) async {
    if (_useMock) return;
    await _db.collection('claims').doc(claimId).update({'status': status});

    // If approved, update attendance status to 'P'
    if (status == 'Approved' &&
        courseSectionId != null &&
        studentId != null &&
        date != null) {
      final attendanceId = '${courseSectionId}_$date';
      final docRef = _db.collection('attendance').doc(attendanceId);
      final docSnap = await docRef.get();
      if (docSnap.exists) {
        await docRef.update({
          'records.$studentId': 'P',
        });
      }
    }
  }
}
