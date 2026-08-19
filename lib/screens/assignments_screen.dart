import 'package:flutter/material.dart';
import '../models/assignment_model.dart';
import '../services/storage_service.dart';

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key});

  @override
  State<AssignmentsScreen> createState() =>
      _AssignmentsScreenState();
}

class _AssignmentsScreenState
    extends State<AssignmentsScreen> {
  List<AssignmentModel> assignments = [];

  @override
  void initState() {
    super.initState();
    _loadAssignments();
  }

  void _loadAssignments() {
    assignments =
        StorageService.getAssignments();
  }

  Future<void> _saveAssignments() async {
    await StorageService.saveAssignments(
      assignments,
    );
  }

  // ============================================================
  // ADD ASSIGNMENT
  // ============================================================

  Future<void> addAssignment() async {
    final titleController =
    TextEditingController();

    final courseController =
    TextEditingController();

    final dueController =
    TextEditingController();

    final result =
    await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          'Add Assignment',
        ),

        content:
        SingleChildScrollView(
          child: Column(
            children: [

              TextField(
                controller:
                titleController,

                decoration:
                const InputDecoration(
                  labelText:
                  'Assignment Title',
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller:
                courseController,

                decoration:
                const InputDecoration(
                  labelText: 'Course',
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                controller:
                dueController,

                decoration:
                const InputDecoration(
                  labelText: 'Due Date',
                  hintText:
                  'e.g. 28 Aug 2026',
                ),
              ),
            ],
          ),
        ),

        actions: [

          TextButton(
            onPressed: () {
              Navigator.pop(
                context,
                false,
              );
            },

            child:
            const Text('Cancel'),
          ),

          ElevatedButton(
            onPressed: () {
              if (titleController
                  .text
                  .trim()
                  .isEmpty) {
                return;
              }

              Navigator.pop(
                context,
                true,
              );
            },

            child:
            const Text('Add'),
          ),
        ],
      ),
    );

    if (result != true) {
      return;
    }

    if (titleController.text
        .trim()
        .isEmpty) {
      return;
    }

    final newAssignment =
    AssignmentModel(
      id: DateTime.now()
          .millisecondsSinceEpoch
          .toString(),

      title:
      titleController.text.trim(),

      course:
      courseController.text.trim(),

      dueDate:
      dueController.text.trim(),

      completed: false,
    );

    setState(() {
      assignments.add(
        newAssignment,
      );
    });

    await _saveAssignments();
  }

  // ============================================================
  // DELETE
  // ============================================================

  Future<void> deleteAssignment(
      String id,
      ) async {
    setState(() {
      assignments.removeWhere(
            (item) => item.id == id,
      );
    });

    await _saveAssignments();
  }

  // ============================================================
  // COMPLETE / UNCOMPLETE
  // ============================================================

  Future<void> toggleAssignment(
      AssignmentModel assignment,
      ) async {
    setState(() {
      assignment.completed =
      !assignment.completed;
    });

    await _saveAssignments();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(
      BuildContext context,
      ) {
    final completed =
        assignments
            .where(
              (item) =>
          item.completed,
        )
            .length;

    final pending =
        assignments
            .where(
              (item) =>
          !item.completed,
        )
            .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Assignments',
          style: TextStyle(
            fontWeight:
            FontWeight.bold,
          ),
        ),

        actions: [

          Padding(
            padding:
            const EdgeInsets.only(
              right: 16,
            ),

            child: Center(
              child: Text(
                '$completed/${assignments.length}',

                style:
                const TextStyle(
                  color:
                  Color(0xFF1565C0),

                  fontWeight:
                  FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),

      body: assignments.isEmpty
          ? const Center(
        child: Text(
          'No assignments yet',
        ),
      )

          : Column(
        children: [

          // ==================================================
          // SUMMARY
          // ==================================================

          Padding(
            padding:
            const EdgeInsets
                .fromLTRB(
              20,
              15,
              20,
              5,
            ),

            child: Row(
              children: [

                Expanded(
                  child:
                  _summaryCard(
                    'Total',
                    '${assignments.length}',
                    Icons.assignment_outlined,
                  ),
                ),

                const SizedBox(
                  width: 10,
                ),

                Expanded(
                  child:
                  _summaryCard(
                    'Pending',
                    '$pending',
                    Icons.pending_actions,
                  ),
                ),

                const SizedBox(
                  width: 10,
                ),

                Expanded(
                  child:
                  _summaryCard(
                    'Done',
                    '$completed',
                    Icons.check_circle_outline,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(
            height: 10,
          ),

          // ==================================================
          // LIST
          // ==================================================

          Expanded(
            child:
            ListView.builder(
              padding:
              const EdgeInsets.all(
                20,
              ),

              itemCount:
              assignments.length,

              itemBuilder:
                  (context, index) {
                final assignment =
                assignments[index];

                return Dismissible(
                  key: ValueKey(
                    assignment.id,
                  ),

                  direction:
                  DismissDirection
                      .endToStart,

                  onDismissed: (_) {
                    deleteAssignment(
                      assignment.id,
                    );
                  },

                  background:
                  Container(
                    margin:
                    const EdgeInsets
                        .only(
                      bottom: 12,
                    ),

                    padding:
                    const EdgeInsets
                        .only(
                      right: 20,
                    ),

                    alignment:
                    Alignment
                        .centerRight,

                    decoration:
                    BoxDecoration(
                      color:
                      Colors.red,

                      borderRadius:
                      BorderRadius
                          .circular(
                        16,
                      ),
                    ),

                    child:
                    const Icon(
                      Icons.delete,
                      color:
                      Colors.white,
                    ),
                  ),

                  child:
                  Container(
                    margin:
                    const EdgeInsets
                        .only(
                      bottom: 12,
                    ),

                    padding:
                    const EdgeInsets
                        .all(
                      16,
                    ),

                    decoration:
                    BoxDecoration(
                      color:
                      Colors.white,

                      borderRadius:
                      BorderRadius
                          .circular(
                        17,
                      ),

                      border:
                      Border.all(
                        color:
                        const Color(
                          0xFFE4EAF0,
                        ),
                      ),
                    ),

                    child: Row(
                      children: [

                        Checkbox(
                          value:
                          assignment
                              .completed,

                          activeColor:
                          const Color(
                            0xFF1565C0,
                          ),

                          onChanged:
                              (_) {
                            toggleAssignment(
                              assignment,
                            );
                          },
                        ),

                        const SizedBox(
                          width: 5,
                        ),

                        Expanded(
                          child:
                          Column(
                            crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                            children: [

                              Text(
                                assignment
                                    .title,

                                style:
                                TextStyle(
                                  fontWeight:
                                  FontWeight
                                      .bold,

                                  fontSize:
                                  15,

                                  decoration:
                                  assignment
                                      .completed
                                      ? TextDecoration
                                      .lineThrough
                                      : null,

                                  color:
                                  assignment
                                      .completed
                                      ? Colors
                                      .grey
                                      : const Color(
                                    0xFF102A43,
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height: 5,
                              ),

                              Text(
                                assignment
                                    .course,

                                style:
                                const TextStyle(
                                  color:
                                  Color(
                                    0xFF1565C0,
                                  ),

                                  fontSize:
                                  12,

                                  fontWeight:
                                  FontWeight
                                      .w600,
                                ),
                              ),

                              const SizedBox(
                                height: 4,
                              ),

                              Text(
                                'Due: ${assignment.dueDate}',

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

                        Icon(
                          assignment
                              .completed
                              ? Icons
                              .check_circle
                              : Icons
                              .pending_actions,

                          color:
                          assignment
                              .completed
                              ? Colors
                              .green
                              : const Color(
                            0xFF1565C0,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton:
      FloatingActionButton(
        onPressed:
        addAssignment,

        backgroundColor:
        const Color(0xFF1565C0),

        foregroundColor:
        Colors.white,

        child:
        const Icon(Icons.add),
      ),
    );
  }

  // ============================================================
  // SUMMARY CARD
  // ============================================================

  Widget _summaryCard(
      String title,
      String value,
      IconData icon,
      ) {
    return Container(
      padding:
      const EdgeInsets.all(12),

      decoration:
      BoxDecoration(
        color: Colors.white,

        borderRadius:
        BorderRadius.circular(14),

        border: Border.all(
          color:
          const Color(0xFFE4EAF0),
        ),
      ),

      child: Column(
        children: [

          Icon(
            icon,
            size: 20,
            color:
            const Color(0xFF1565C0),
          ),

          const SizedBox(
            height: 5,
          ),

          Text(
            value,

            style:
            const TextStyle(
              fontSize: 18,
              fontWeight:
              FontWeight.bold,
              color:
              Color(0xFF102A43),
            ),
          ),

          Text(
            title,

            style:
            const TextStyle(
              fontSize: 10,
              color:
              Color(0xFF718096),
            ),
          ),
        ],
      ),
    );
  }
}