import 'package:flutter/material.dart';

import '../services/storage_service.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({
    super.key,
  });

  @override
  State<AttendanceScreen> createState() =>
      _AttendanceScreenState();
}

class _AttendanceScreenState
    extends State<AttendanceScreen> {
  List<Map<String, dynamic>>
  attendance = [];

  @override
  void initState() {
    super.initState();
    _loadAttendance();
  }

  // ============================================================
  // LOAD ATTENDANCE
  // ============================================================

  void _loadAttendance() {
    final courses =
    StorageService.getCourses();

    final savedAttendance =
    StorageService.getAttendance();

    final List<Map<String, dynamic>>
    updatedAttendance = [];

    // Every course must have attendance
    for (final course in courses) {
      final existing =
      savedAttendance.cast<
          Map<String, dynamic>?>().firstWhere(
            (item) =>
        item?['courseCode']
            ?.toString()
            .toLowerCase() ==
            course.code.toLowerCase(),
        orElse: () => null,
      );

      if (existing != null) {
        updatedAttendance.add({
          'courseCode': course.code,
          'courseName': course.name,
          'present':
          _toInt(existing['present']),
          'total':
          _toInt(existing['total']),
        });
      } else {
        updatedAttendance.add({
          'courseCode': course.code,
          'courseName': course.name,
          'present': 0,
          'total': 0,
        });
      }
    }

    attendance = updatedAttendance;
  }

  int _toInt(dynamic value) {
    return int.tryParse(
      value?.toString() ?? '0',
    ) ??
        0;
  }

  // ============================================================
  // MARK PRESENT
  // ============================================================

  Future<void> markPresent(
      int index,
      ) async {
    final item =
    attendance[index];

    final present =
    _toInt(item['present']);

    final total =
    _toInt(item['total']);

    setState(() {
      attendance[index] = {
        ...item,
        'present': present + 1,
        'total': total + 1,
      };
    });

    await StorageService.saveAttendance(
      attendance,
    );
  }

  // ============================================================
  // MARK ABSENT
  // ============================================================

  Future<void> markAbsent(
      int index,
      ) async {
    final item =
    attendance[index];

    final total =
    _toInt(item['total']);

    setState(() {
      attendance[index] = {
        ...item,
        'present': _toInt(item['present']),
        'total': total + 1,
      };
    });

    await StorageService.saveAttendance(
      attendance,
    );
  }

  // ============================================================
  // RESET COURSE
  // ============================================================

  Future<void> resetCourse(
      int index,
      ) async {
    final item =
    attendance[index];

    setState(() {
      attendance[index] = {
        ...item,
        'present': 0,
        'total': 0,
      };
    });

    await StorageService.saveAttendance(
      attendance,
    );
  }

  // ============================================================
  // OVERALL ATTENDANCE
  // ============================================================

  double get overallAttendance {
    int present = 0;
    int total = 0;

    for (final item in attendance) {
      present +=
          _toInt(item['present']);

      total +=
          _toInt(item['total']);
    }

    if (total == 0) {
      return 0;
    }

    return present / total * 100;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Attendance',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _loadAttendance();
          });
        },

        child: attendance.isEmpty
            ? ListView(
          children: const [
            SizedBox(
              height: 250,
            ),
            Center(
              child: Text(
                'No courses available',
              ),
            ),
          ],
        )
            : ListView(
          padding:
          const EdgeInsets.all(20),

          children: [
            // ==================================================
            // OVERALL CARD
            // ==================================================

            Container(
              padding:
              const EdgeInsets.all(
                22,
              ),

              decoration:
              BoxDecoration(
                color:
                const Color(
                  0xFF1565C0,
                ),

                borderRadius:
                BorderRadius.circular(
                  20,
                ),
              ),

              child: Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,

                    decoration:
                    BoxDecoration(
                      color: Colors
                          .white
                          .withOpacity(
                        0.15,
                      ),

                      shape:
                      BoxShape.circle,
                    ),

                    child: Center(
                      child: Text(
                        '${overallAttendance.round()}%',

                        style:
                        const TextStyle(
                          color:
                          Colors.white,
                          fontSize:
                          19,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                    width: 18,
                  ),

                  const Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                      children: [
                        Text(
                          'Overall Attendance',

                          style:
                          TextStyle(
                            color:
                            Colors.white,
                            fontSize:
                            18,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),

                        SizedBox(
                          height: 5,
                        ),

                        Text(
                          'Based on all your courses',

                          style:
                          TextStyle(
                            color:
                            Colors.white70,
                            fontSize:
                            12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(
              height: 22,
            ),

            const Text(
              'Course Attendance',

              style: TextStyle(
                fontSize: 19,
                fontWeight:
                FontWeight.bold,
                color:
                Color(0xFF102A43),
              ),
            ),

            const SizedBox(
              height: 12,
            ),

            // ==================================================
            // COURSES
            // ==================================================

            ...List.generate(
              attendance.length,
                  (index) {
                final item =
                attendance[index];

                final present =
                _toInt(
                  item['present'],
                );

                final total =
                _toInt(
                  item['total'],
                );

                final percentage =
                total == 0
                    ? 0.0
                    : present /
                    total;

                return Container(
                  margin:
                  const EdgeInsets.only(
                    bottom: 14,
                  ),

                  padding:
                  const EdgeInsets.all(
                    17,
                  ),

                  decoration:
                  BoxDecoration(
                    color:
                    Colors.white,

                    borderRadius:
                    BorderRadius.circular(
                      18,
                    ),

                    border:
                    Border.all(
                      color:
                      const Color(
                        0xFFE4EAF0,
                      ),
                    ),
                  ),

                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                    children: [
                      Row(
                        children: [
                          Container(
                            padding:
                            const EdgeInsets
                                .all(
                              10,
                            ),

                            decoration:
                            BoxDecoration(
                              color:
                              const Color(
                                0xFFEAF3FF,
                              ),

                              borderRadius:
                              BorderRadius
                                  .circular(
                                11,
                              ),
                            ),

                            child:
                            const Icon(
                              Icons
                                  .menu_book_outlined,
                              color:
                              Color(
                                0xFF1565C0,
                              ),
                            ),
                          ),

                          const SizedBox(
                            width: 12,
                          ),

                          Expanded(
                            child:
                            Column(
                              crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                              children: [
                                Text(
                                  item['courseName']
                                      ?.toString() ??
                                      'Course',

                                  maxLines:
                                  2,

                                  overflow:
                                  TextOverflow
                                      .ellipsis,

                                  style:
                                  const TextStyle(
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                    fontSize:
                                    15,
                                    color:
                                    Color(
                                      0xFF102A43,
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  height:
                                  4,
                                ),

                                Text(
                                  item['courseCode']
                                      ?.toString() ??
                                      '',

                                  style:
                                  const TextStyle(
                                    color:
                                    Color(
                                      0xFF718096,
                                    ),
                                    fontSize:
                                    12,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          PopupMenuButton<
                              String>(
                            onSelected:
                                (value) {
                              if (value ==
                                  'reset') {
                                resetCourse(
                                  index,
                                );
                              }
                            },

                            itemBuilder:
                                (_) =>
                            const [
                              PopupMenuItem(
                                value:
                                'reset',
                                child:
                                Text(
                                  'Reset',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 16,
                      ),

                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment
                            .spaceBetween,
                        children: [
                          Text(
                            '$present / $total classes',

                            style:
                            const TextStyle(
                              color:
                              Color(
                                0xFF52606D,
                              ),
                              fontSize:
                              13,
                            ),
                          ),

                          Text(
                            '${(percentage * 100).round()}%',

                            style:
                            const TextStyle(
                              color:
                              Color(
                                0xFF1565C0,
                              ),
                              fontWeight:
                              FontWeight
                                  .bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      LinearProgressIndicator(
                        value:
                        percentage,

                        minHeight: 7,

                        borderRadius:
                        BorderRadius
                            .circular(
                          10,
                        ),

                        backgroundColor:
                        const Color(
                          0xFFE9EEF4,
                        ),

                        color:
                        const Color(
                          0xFF1565C0,
                        ),
                      ),

                      const SizedBox(
                        height: 14,
                      ),

                      Row(
                        children: [
                          Expanded(
                            child:
                            OutlinedButton.icon(
                              onPressed:
                                  () {
                                markPresent(
                                  index,
                                );
                              },

                              icon:
                              const Icon(
                                Icons
                                    .check,
                                size:
                                18,
                              ),

                              label:
                              const Text(
                                'Present',
                              ),
                            ),
                          ),

                          const SizedBox(
                            width: 10,
                          ),

                          Expanded(
                            child:
                            OutlinedButton.icon(
                              onPressed:
                                  () {
                                markAbsent(
                                  index,
                                );
                              },

                              icon:
                              const Icon(
                                Icons
                                    .close,
                                size:
                                18,
                              ),

                              label:
                              const Text(
                                'Absent',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}