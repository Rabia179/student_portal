import 'package:flutter/material.dart';

class TimetableScreen extends StatelessWidget {
  const TimetableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final days = [
      {
        'day': 'Monday',
        'classes': [
          ['Mobile Application Development', '10:00 AM', 'Room 204'],
          ['Database Systems', '12:00 PM', 'Lab 02'],
        ],
      },
      {
        'day': 'Tuesday',
        'classes': [
          ['Software Engineering', '09:00 AM', 'Room 105'],
          ['Mobile Computing', '11:00 AM', 'Room 201'],
        ],
      },
      {
        'day': 'Wednesday',
        'classes': [
          ['Database Systems', '10:00 AM', 'Lab 02'],
          ['Software Engineering', '01:00 PM', 'Room 105'],
        ],
      },
      {
        'day': 'Thursday',
        'classes': [
          ['Mobile Application Development', '09:00 AM', 'Room 204'],
          ['Mobile Computing', '12:00 PM', 'Room 201'],
        ],
      },
      {
        'day': 'Friday',
        'classes': [
          ['Software Engineering', '10:00 AM', 'Room 105'],
        ],
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Timetable',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: days.length,
        itemBuilder: (context, index) {
          final day = days[index];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                day['day'] as String,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF102A43),
                ),
              ),
              const SizedBox(height: 10),
              ...(day['classes'] as List).map(
                    (item) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFE4EAF0),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF3FF),
                            borderRadius:
                            BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.schedule,
                            color: Color(0xFF1565C0),
                          ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                item[0],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${item[1]} • ${item[2]}',
                                style: const TextStyle(
                                  color: Color(0xFF718096),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
    );
  }
}