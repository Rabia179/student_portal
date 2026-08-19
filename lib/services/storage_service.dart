import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/student_model.dart';
import '../models/course_model.dart';
import '../models/assignment_model.dart';
import '../models/announcement_model.dart';

class StorageService {
  static late SharedPreferences _prefs;

  // ============================================================
  // LIVE DATA NOTIFIER
  // ============================================================

  static final ValueNotifier<int> dataVersion =
  ValueNotifier<int>(0);

  static void _notifyChange() {
    dataVersion.value++;
  }

  // ============================================================
  // INITIALIZE
  // ============================================================

  static Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();

    if (!_prefs.containsKey('student')) {
      await saveStudent(
        StudentModel(
          name: 'Rabia Qadir',
          studentId: 'SP-2026-001',
          department: 'Software Engineering',
          semester: '5th Semester',
          email: 'student@example.com',
          phone: '0300-0000000',
          cgpa: '3.42',
        ),
      );
    }

    if (!_prefs.containsKey('courses')) {
      await saveCourses(
        _defaultCourses(),
        notify: false,
      );
    }

    if (!_prefs.containsKey('assignments')) {
      await saveAssignments(
        _defaultAssignments(),
        notify: false,
      );
    }

    if (!_prefs.containsKey('announcements')) {
      await saveAnnouncements(
        _defaultAnnouncements(),
        notify: false,
      );
    }

    if (!_prefs.containsKey('attendance')) {
      await saveAttendance(
        _defaultAttendance(),
        notify: false,
      );
    }
  }

  // ============================================================
  // LOGIN
  // ============================================================

  static bool get isLoggedIn {
    return _prefs.getBool('loggedIn') ?? false;
  }

  static Future<void> login() async {
    await _prefs.setBool('loggedIn', true);
  }

  static Future<void> logout() async {
    await _prefs.setBool('loggedIn', false);
  }

  // ============================================================
  // STUDENT
  // ============================================================

  static StudentModel getStudent() {
    final data = _prefs.getString('student');

    if (data == null) {
      return StudentModel(
        name: 'Student',
        studentId: 'ST-001',
        department: 'Software Engineering',
        semester: '5th Semester',
        email: 'student@example.com',
        phone: '',
        cgpa: '3.42',
      );
    }

    return StudentModel.fromMap(
      jsonDecode(data),
    );
  }

  static Future<void> saveStudent(
      StudentModel student,
      ) async {
    await _prefs.setString(
      'student',
      jsonEncode(student.toMap()),
    );

    _notifyChange();
  }

  // ============================================================
  // COURSES
  // ============================================================

  static List<CourseModel> getCourses() {
    final data = _prefs.getString('courses');

    if (data == null || data.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded =
      jsonDecode(data);

      return decoded
          .map(
            (item) => CourseModel.fromMap(
          Map<String, dynamic>.from(item),
        ),
      )
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveCourses(
      List<CourseModel> courses, {
        bool notify = true,
      }) async {
    final encoded = courses
        .map(
          (course) => course.toMap(),
    )
        .toList();

    await _prefs.setString(
      'courses',
      jsonEncode(encoded),
    );

    if (notify) {
      _notifyChange();
    }
  }

  // ============================================================
  // ASSIGNMENTS
  // ============================================================

  static List<AssignmentModel> getAssignments() {
    final data =
    _prefs.getString('assignments');

    if (data == null || data.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded =
      jsonDecode(data);

      return decoded
          .map(
            (item) => AssignmentModel.fromMap(
          Map<String, dynamic>.from(item),
        ),
      )
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveAssignments(
      List<AssignmentModel> assignments, {
        bool notify = true,
      }) async {
    final encoded = assignments
        .map(
          (item) => item.toMap(),
    )
        .toList();

    await _prefs.setString(
      'assignments',
      jsonEncode(encoded),
    );

    if (notify) {
      _notifyChange();
    }
  }

  // ============================================================
  // ATTENDANCE
  // ============================================================

  static List<Map<String, dynamic>>
  getAttendance() {
    final data =
    _prefs.getString('attendance');

    if (data == null || data.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded =
      jsonDecode(data);

      return decoded
          .map(
            (item) =>
        Map<String, dynamic>.from(item),
      )
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveAttendance(
      List<Map<String, dynamic>> attendance, {
        bool notify = true,
      }) async {
    await _prefs.setString(
      'attendance',
      jsonEncode(attendance),
    );

    if (notify) {
      _notifyChange();
    }
  }

  static double getOverallAttendance() {
    final attendance =
    getAttendance();

    if (attendance.isEmpty) {
      return 0;
    }

    int totalClasses = 0;
    int totalPresent = 0;

    for (final item in attendance) {
      final total =
          int.tryParse(
            '${item['total'] ?? 0}',
          ) ??
              0;

      final present =
          int.tryParse(
            '${item['present'] ?? 0}',
          ) ??
              0;

      totalClasses += total;
      totalPresent += present;
    }

    if (totalClasses == 0) {
      return 0;
    }

    return (totalPresent /
        totalClasses) *
        100;
  }

  // ============================================================
  // ANNOUNCEMENTS
  // ============================================================

  static List<AnnouncementModel>
  getAnnouncements() {
    final data =
    _prefs.getString('announcements');

    if (data == null || data.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded =
      jsonDecode(data);

      return decoded
          .map(
            (item) =>
            AnnouncementModel.fromMap(
              Map<String, dynamic>.from(
                item,
              ),
            ),
      )
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveAnnouncements(
      List<AnnouncementModel> announcements, {
        bool notify = true,
      }) async {
    await _prefs.setString(
      'announcements',
      jsonEncode(
        announcements
            .map(
              (item) => item.toMap(),
        )
            .toList(),
      ),
    );

    if (notify) {
      _notifyChange();
    }
  }

  // ============================================================
  // DEFAULT COURSES
  // ============================================================

  static List<CourseModel>
  _defaultCourses() {
    return [
      CourseModel(
        id: '1',
        name:
        'Mobile Application Development',
        code: 'CSC303',
        teacher: 'Dr. Ahmed',
        credits: '3',
        progress: '78',
      ),
      CourseModel(
        id: '2',
        name: 'Database Systems',
        code: 'CSC323',
        teacher: 'Ms. Sara',
        credits: '3',
        progress: '65',
      ),
      CourseModel(
        id: '3',
        name: 'Software Engineering',
        code: 'CSC325',
        teacher: 'Dr. Ali',
        credits: '3',
        progress: '82',
      ),
      CourseModel(
        id: '4',
        name: 'Mobile Computing',
        code: 'CSC336',
        teacher: 'Mr. Hamza',
        credits: '3',
        progress: '70',
      ),
    ];
  }

  // ============================================================
  // DEFAULT ASSIGNMENTS
  // ============================================================

  static List<AssignmentModel>
  _defaultAssignments() {
    return [
      AssignmentModel(
        id: '1',
        title:
        'Flutter UI Implementation',
        course: 'CSC303',
        dueDate: '20 Aug 2026',
        completed: false,
      ),
      AssignmentModel(
        id: '2',
        title: 'Database ER Diagram',
        course: 'CSC323',
        dueDate: '22 Aug 2026',
        completed: false,
      ),
      AssignmentModel(
        id: '3',
        title: 'SE Case Study',
        course: 'CSC325',
        dueDate: '25 Aug 2026',
        completed: true,
      ),
    ];
  }

  // ============================================================
  // DEFAULT ATTENDANCE
  // ============================================================

  static List<Map<String, dynamic>>
  _defaultAttendance() {
    return [
      {
        'courseCode': 'CSC303',
        'courseName':
        'Mobile Application Development',
        'present': 22,
        'total': 25,
      },
      {
        'courseCode': 'CSC323',
        'courseName':
        'Database Systems',
        'present': 21,
        'total': 25,
      },
      {
        'courseCode': 'CSC325',
        'courseName':
        'Software Engineering',
        'present': 22,
        'total': 25,
      },
      {
        'courseCode': 'CSC336',
        'courseName':
        'Mobile Computing',
        'present': 20,
        'total': 25,
      },
    ];
  }

  // ============================================================
  // DEFAULT ANNOUNCEMENTS
  // ============================================================

  static List<AnnouncementModel>
  _defaultAnnouncements() {
    return [
      AnnouncementModel(
        id: '1',
        title:
        'Midterm Examination Schedule',
        description:
        'The midterm examination schedule has been published.',
        date: '18 Aug 2026',
        type: 'Exam',
      ),
      AnnouncementModel(
        id: '2',
        title:
        'Assignment Submission',
        description:
        'Students are requested to submit assignments before the deadline.',
        date: '17 Aug 2026',
        type: 'Academic',
      ),
      AnnouncementModel(
        id: '3',
        title: 'University Notice',
        description:
        'Please check the student portal regularly for important updates.',
        date: '15 Aug 2026',
        type: 'General',
      ),
    ];
  }
}