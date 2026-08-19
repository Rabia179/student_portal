import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../widgets/dashboard_card.dart';

import 'grades_screen.dart';
import 'timetable_screen.dart';
import 'announcements_screen.dart';
import 'assignments_screen.dart';
import 'attendance_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
  });

  Future<void> _openScreen(
      BuildContext context,
      Widget screen,
      ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => screen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable:
      StorageService.dataVersion,

      builder: (
          context,
          version,
          child,
          ) {
        // Get fresh data every time
        // StorageService changes.

        final student =
        StorageService.getStudent();

        final courses =
        StorageService.getCourses();

        final assignments =
        StorageService.getAssignments();

        final attendance =
        StorageService
            .getOverallAttendance();

        final pendingTasks =
            assignments
                .where(
                  (item) =>
              !item.completed,
            )
                .length;

        final upcomingAssignments =
        assignments
            .where(
              (item) =>
          !item.completed,
        )
            .take(3)
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Dashboard',
              style: TextStyle(
                fontWeight:
                FontWeight.bold,
              ),
            ),

            actions: [
              IconButton(
                onPressed: () {
                  _openScreen(
                    context,
                    const AnnouncementsScreen(),
                  );
                },

                icon: const Icon(
                  Icons
                      .notifications_none,
                ),
              ),
            ],
          ),

          body: RefreshIndicator(
            onRefresh: () async {
              // Data is already loaded
              // from SharedPreferences.
              // Rebuilding happens
              // through dataVersion.
            },

            child:
            SingleChildScrollView(
              physics:
              const AlwaysScrollableScrollPhysics(),

              padding:
              const EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment
                    .start,

                children: [

                  // ==================================================
                  // WELCOME
                  // ==================================================

                  _welcomeCard(
                    student.name,
                    student.department,
                  ),

                  const SizedBox(
                    height: 22,
                  ),

                  // ==================================================
                  // ACADEMIC OVERVIEW
                  // ==================================================

                  const Text(
                    'Academic Overview',

                    style: TextStyle(
                      fontSize: 19,
                      fontWeight:
                      FontWeight.bold,
                      color:
                      Color(0xFF102A43),
                    ),
                  ),

                  const SizedBox(
                    height: 14,
                  ),

                  GridView.count(
                    crossAxisCount: 2,

                    shrinkWrap: true,

                    physics:
                    const NeverScrollableScrollPhysics(),

                    mainAxisSpacing: 12,

                    crossAxisSpacing: 12,

                    childAspectRatio:
                    1.05,

                    children: [

                      // ================================
                      // CGPA
                      // ================================

                      DashboardCard(
                        title:
                        'Current CGPA',

                        value:
                        student.cgpa,

                        icon:
                        Icons.school_outlined,

                        onTap: () {
                          _openScreen(
                            context,
                            const GradesScreen(),
                          );
                        },
                      ),

                      // ================================
                      // ATTENDANCE
                      // ================================

                      DashboardCard(
                        title:
                        'Attendance',

                        value:
                        '${attendance.round()}%',

                        icon:
                        Icons
                            .bar_chart_outlined,

                        onTap: () {
                          _openScreen(
                            context,
                            const AttendanceScreen(),
                          );
                        },
                      ),

                      // ================================
                      // COURSES
                      // ================================

                      DashboardCard(
                        title:
                        'Courses',

                        value:
                        '${courses.length}',

                        icon:
                        Icons
                            .menu_book_outlined,
                      ),

                      // ================================
                      // PENDING TASKS
                      // ================================

                      DashboardCard(
                        title:
                        'Pending Tasks',

                        value:
                        '$pendingTasks',

                        icon:
                        Icons
                            .assignment_outlined,

                        onTap: () {
                          _openScreen(
                            context,
                            const AssignmentsScreen(),
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 25,
                  ),

                  // ==================================================
                  // TODAY'S SCHEDULE
                  // ==================================================

                  _sectionHeader(
                    'Today\'s Schedule',
                    'View all',

                        () {
                      _openScreen(
                        context,
                        const TimetableScreen(),
                      );
                    },
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  _scheduleCard(
                    'Mobile Application Development',
                    '10:00 AM - 11:30 AM',
                    'Room 204',
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  _scheduleCard(
                    'Database Systems',
                    '12:00 PM - 01:30 PM',
                    'Lab 02',
                  ),

                  const SizedBox(
                    height: 25,
                  ),

                  // ==================================================
                  // UPCOMING ASSIGNMENTS
                  // ==================================================

                  _sectionHeader(
                    'Upcoming Assignments',
                    'View all',

                        () {
                      _openScreen(
                        context,
                        const AssignmentsScreen(),
                      );
                    },
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  if (upcomingAssignments
                      .isEmpty)
                    _emptyAssignmentsCard(),

                  ...upcomingAssignments
                      .map(
                        (assignment) =>
                        _assignmentCard(
                          assignment.title,
                          assignment.course,
                          assignment.dueDate,
                        ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // WELCOME CARD
  // ============================================================

  Widget _welcomeCard(
      String name,
      String department,
      ) {
    return Container(
      width: double.infinity,

      padding:
      const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color:
        const Color(0xFF1565C0),

        borderRadius:
        BorderRadius.circular(22),
      ),

      child: Row(
        children: [

          CircleAvatar(
            radius: 31,

            backgroundColor:
            Colors.white
                .withOpacity(0.18),

            child: Text(
              name.isNotEmpty
                  ? name[0].toUpperCase()
                  : 'S',

              style:
              const TextStyle(
                color:
                Colors.white,

                fontSize: 26,

                fontWeight:
                FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(
            width: 16,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment
                  .start,

              children: [

                const Text(
                  'Welcome back!',

                  style:
                  TextStyle(
                    color:
                    Colors.white70,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(
                  name,

                  maxLines: 1,

                  overflow:
                  TextOverflow
                      .ellipsis,

                  style:
                  const TextStyle(
                    color:
                    Colors.white,

                    fontSize: 21,

                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 3,
                ),

                Text(
                  department,

                  maxLines: 1,

                  overflow:
                  TextOverflow
                      .ellipsis,

                  style:
                  const TextStyle(
                    color:
                    Colors.white70,

                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION HEADER
  // ============================================================

  Widget _sectionHeader(
      String title,
      String action,
      VoidCallback onTap,
      ) {
    return Row(
      children: [

        Expanded(
          child: Text(
            title,

            style:
            const TextStyle(
              fontSize: 18,

              fontWeight:
              FontWeight.bold,

              color:
              Color(0xFF102A43),
            ),
          ),
        ),

        TextButton(
          onPressed: onTap,

          child: Text(
            action,

            style:
            const TextStyle(
              color:
              Color(0xFF1565C0),

              fontWeight:
              FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // SCHEDULE
  // ============================================================

  Widget _scheduleCard(
      String title,
      String time,
      String room,
      ) {
    return Container(
      padding:
      const EdgeInsets.all(16),

      decoration:
      BoxDecoration(
        color:
        Colors.white,

        borderRadius:
        BorderRadius.circular(16),

        border: Border.all(
          color:
          const Color(0xFFE4EAF0),
        ),
      ),

      child: Row(
        children: [

          Container(
            width: 46,
            height: 46,

            decoration:
            BoxDecoration(
              color:
              const Color(0xFFEAF3FF),

              borderRadius:
              BorderRadius.circular(
                13,
              ),
            ),

            child: const Icon(
              Icons.schedule,

              color:
              Color(0xFF1565C0),
            ),
          ),

          const SizedBox(
            width: 14,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment
                  .start,

              children: [

                Text(
                  title,

                  maxLines: 2,

                  overflow:
                  TextOverflow.ellipsis,

                  style:
                  const TextStyle(
                    fontWeight:
                    FontWeight.bold,

                    color:
                    Color(0xFF102A43),
                  ),
                ),

                const SizedBox(
                  height: 5,
                ),

                Text(
                  '$time • $room',

                  maxLines: 1,

                  overflow:
                  TextOverflow.ellipsis,

                  style:
                  const TextStyle(
                    color:
                    Color(0xFF718096),

                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ASSIGNMENT
  // ============================================================

  Widget _assignmentCard(
      String title,
      String course,
      String dueDate,
      ) {
    return Container(
      margin:
      const EdgeInsets.only(
        bottom: 10,
      ),

      padding:
      const EdgeInsets.all(16),

      decoration:
      BoxDecoration(
        color:
        Colors.white,

        borderRadius:
        BorderRadius.circular(16),

        border: Border.all(
          color:
          const Color(0xFFE4EAF0),
        ),
      ),

      child: Row(
        children: [

          Container(
            padding:
            const EdgeInsets.all(9),

            decoration:
            BoxDecoration(
              color:
              const Color(0xFFEAF3FF),

              borderRadius:
              BorderRadius.circular(
                10,
              ),
            ),

            child: const Icon(
              Icons
                  .assignment_outlined,

              color:
              Color(0xFF1565C0),
            ),
          ),

          const SizedBox(
            width: 13,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment
                  .start,

              children: [

                Text(
                  title,

                  maxLines: 2,

                  overflow:
                  TextOverflow.ellipsis,

                  style:
                  const TextStyle(
                    fontWeight:
                    FontWeight.bold,

                    color:
                    Color(0xFF102A43),
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(
                  '$course • Due $dueDate',

                  maxLines: 1,

                  overflow:
                  TextOverflow.ellipsis,

                  style:
                  const TextStyle(
                    color:
                    Color(0xFF718096),

                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.chevron_right,

            color:
            Color(0xFF9AA5B1),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // EMPTY
  // ============================================================

  Widget _emptyAssignmentsCard() {
    return Container(
      width: double.infinity,

      padding:
      const EdgeInsets.symmetric(
        vertical: 25,
        horizontal: 20,
      ),

      decoration:
      BoxDecoration(
        color:
        Colors.white,

        borderRadius:
        BorderRadius.circular(16),

        border: Border.all(
          color:
          const Color(0xFFE4EAF0),
        ),
      ),

      child: const Column(
        children: [

          Icon(
            Icons
                .assignment_turned_in_outlined,

            size: 38,

            color:
            Color(0xFF1565C0),
          ),

          SizedBox(
            height: 10,
          ),

          Text(
            'No pending assignments',

            style:
            TextStyle(
              fontWeight:
              FontWeight.bold,

              color:
              Color(0xFF102A43),
            ),
          ),

          SizedBox(
            height: 4,
          ),

          Text(
            'You are all caught up!',

            style:
            TextStyle(
              fontSize: 12,

              color:
              Color(0xFF718096),
            ),
          ),
        ],
      ),
    );
  }
}