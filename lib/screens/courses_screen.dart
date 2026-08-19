import 'package:flutter/material.dart';

import '../models/course_model.dart';
import '../services/storage_service.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() =>
      _CoursesScreenState();
}

class _CoursesScreenState
    extends State<CoursesScreen> {
  late List<CourseModel> courses;
  String search = '';

  @override
  void initState() {
    super.initState();
    courses = StorageService.getCourses();
  }

  List<CourseModel> get filteredCourses {
    if (search.trim().isEmpty) {
      return courses;
    }

    final query = search.toLowerCase();

    return courses.where((course) {
      return course.name
          .toLowerCase()
          .contains(query) ||
          course.code
              .toLowerCase()
              .contains(query);
    }).toList();
  }

  // ============================================================
  // ADD COURSE
  // ============================================================

  Future<void> addCourse() async {
    final nameController =
    TextEditingController();

    final codeController =
    TextEditingController();

    final teacherController =
    TextEditingController();

    final creditsController =
    TextEditingController(text: '3');

    final result =
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Add Course',
          ),

          content:
          SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller:
                  nameController,
                  decoration:
                  const InputDecoration(
                    labelText:
                    'Course Name',
                  ),
                ),

                const SizedBox(
                  height: 12,
                ),

                TextField(
                  controller:
                  codeController,
                  decoration:
                  const InputDecoration(
                    labelText:
                    'Course Code',
                  ),
                ),

                const SizedBox(
                  height: 12,
                ),

                TextField(
                  controller:
                  teacherController,
                  decoration:
                  const InputDecoration(
                    labelText:
                    'Teacher',
                  ),
                ),

                const SizedBox(
                  height: 12,
                ),

                TextField(
                  controller:
                  creditsController,
                  keyboardType:
                  TextInputType.number,
                  decoration:
                  const InputDecoration(
                    labelText:
                    'Credit Hours',
                  ),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child:
              const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                if (nameController
                    .text
                    .trim()
                    .isEmpty ||
                    codeController
                        .text
                        .trim()
                        .isEmpty) {
                  return;
                }

                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              child: const Text(
                'Save',
              ),
            ),
          ],
        );
      },
    );

    if (result != true) {
      return;
    }

    final name =
    nameController.text.trim();

    final code =
    codeController.text.trim();

    final teacher =
    teacherController.text.trim();

    final credits =
    creditsController.text.trim();

    final id = DateTime.now()
        .millisecondsSinceEpoch
        .toString();

    // ============================================================
    // CREATE COURSE
    // ============================================================

    final newCourse = CourseModel(
      id: id,
      name: name,
      code: code,
      teacher: teacher,
      credits: credits,
      progress: '0',
    );

    setState(() {
      courses.add(newCourse);
    });

    await StorageService.saveCourses(
      courses,
    );

    // ============================================================
    // CREATE ATTENDANCE RECORD
    // ============================================================

    final attendance =
    StorageService.getAttendance();

    final exists =
    attendance.any((item) {
      final existingCode =
      item['courseCode']
          ?.toString()
          .toLowerCase();

      return existingCode ==
          code.toLowerCase();
    });

    if (!exists) {
      attendance.add({
        'courseCode': code,
        'courseName': name,
        'present': 0,
        'total': 0,
      });

      await StorageService.saveAttendance(
        attendance,
      );
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(
          '$name added successfully',
        ),
      ),
    );
  }

  // ============================================================
  // DELETE COURSE
  // ============================================================

  Future<void> deleteCourse(
      CourseModel course,
      ) async {
    setState(() {
      courses.removeWhere(
            (item) => item.id == course.id,
      );
    });

    await StorageService.saveCourses(
      courses,
    );

    // Remove its attendance too
    final attendance =
    StorageService.getAttendance();

    attendance.removeWhere(
          (item) =>
      item['courseCode']
          ?.toString()
          .toLowerCase() ==
          course.code.toLowerCase(),
    );

    await StorageService.saveAttendance(
      attendance,
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Courses',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          IconButton(
            onPressed: addCourse,
            icon:
            const Icon(Icons.add),
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding:
            const EdgeInsets.fromLTRB(
              20,
              8,
              20,
              15,
            ),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  search = value;
                });
              },

              decoration:
              const InputDecoration(
                hintText:
                'Search courses...',
                prefixIcon:
                Icon(Icons.search),
              ),
            ),
          ),

          Expanded(
            child:
            filteredCourses.isEmpty
                ? const Center(
              child: Text(
                'No courses found',
              ),
            )
                : ListView.builder(
              padding:
              const EdgeInsets
                  .symmetric(
                horizontal: 20,
              ),
              itemCount:
              filteredCourses
                  .length,
              itemBuilder:
                  (context, index) {
                final course =
                filteredCourses[
                index];

                final progress =
                    double.tryParse(
                      course
                          .progress,
                    ) ??
                        0;

                return Container(
                  margin:
                  const EdgeInsets
                      .only(
                    bottom: 14,
                  ),

                  padding:
                  const EdgeInsets
                      .all(17),

                  decoration:
                  BoxDecoration(
                    color:
                    Colors.white,

                    borderRadius:
                    BorderRadius
                        .circular(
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
                              12,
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
                                12,
                              ),
                            ),

                            child:
                            const Icon(
                              Icons
                                  .menu_book,
                              color:
                              Color(
                                0xFF1565C0,
                              ),
                            ),
                          ),

                          const SizedBox(
                            width: 13,
                          ),

                          Expanded(
                            child:
                            Column(
                              crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                              children: [
                                Text(
                                  course
                                      .name,

                                  style:
                                  const TextStyle(
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                    fontSize:
                                    16,
                                  ),
                                ),

                                const SizedBox(
                                  height:
                                  4,
                                ),

                                Text(
                                  '${course.code} • ${course.credits} Credits',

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
                                  'delete') {
                                deleteCourse(
                                  course,
                                );
                              }
                            },

                            itemBuilder:
                                (_) =>
                            const [
                              PopupMenuItem(
                                value:
                                'delete',
                                child:
                                Text(
                                  'Delete',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 14,
                      ),

                      Text(
                        'Teacher: ${course.teacher}',

                        style:
                        const TextStyle(
                          color:
                          Color(
                            0xFF52606D,
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment
                            .spaceBetween,
                        children: [
                          const Text(
                            'Course Progress',
                            style:
                            TextStyle(
                              fontSize:
                              12,
                              color:
                              Color(
                                0xFF718096,
                              ),
                            ),
                          ),

                          Text(
                            '${course.progress}%',

                            style:
                            const TextStyle(
                              fontWeight:
                              FontWeight
                                  .bold,
                              color:
                              Color(
                                0xFF1565C0,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 7,
                      ),

                      LinearProgressIndicator(
                        value:
                        (progress /
                            100)
                            .clamp(
                          0.0,
                          1.0,
                        ),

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
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton:
      FloatingActionButton(
        onPressed: addCourse,

        backgroundColor:
        const Color(0xFF1565C0),

        foregroundColor:
        Colors.white,

        child:
        const Icon(Icons.add),
      ),
    );
  }
}