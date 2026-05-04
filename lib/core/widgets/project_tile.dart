import 'package:flutter/material.dart';
import 'package:strinkit/core/utils/date_helper.dart';
import 'package:strinkit/model/project_model.dart';
import 'package:strinkit/pages/home/task_screen.dart';

class ProjectTile extends StatelessWidget {
  final Project item;

  const ProjectTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 10,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.white,
      color: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.grey.shade400, // 👈 border color
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          (item.startDate != null && item.endDate != null)
                              ? '${DateHelper.getDateFormatting(item.startDate)} - ${DateHelper.getDateFormatting(item.endDate)}'
                              : 'No timeline provided',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.checklist,
                            size: 20,
                            color: Colors.green,
                          ),
                          const SizedBox(width: 15),
                          GestureDetector(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => TaskScreen()),
                              );
                            },
                            child: Text(
                              "${item.taskCount} tasks",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 15, height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.bug_report,
                            color: Colors.red,
                            size: 20,
                          ),
                          const SizedBox(width: 15),
                          GestureDetector(
                            onTap: () {},
                            child: Text(
                              "${item.bugCount} bugs",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 25),
            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(16),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  ...item.members
                      .take(2)
                      .map(
                        (u) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: CircleAvatar(
                            radius: 16,
                            child: Text(u.initials),
                          ),
                        ),
                      ),
                  if (item.members.length > 2)
                    Text(
                      "+${item.members.length - 2}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  const Spacer(),
                  Row(
                    children: const [
                      Icon(Icons.access_time, size: 16),
                      SizedBox(width: 4),
                      Text("Timesheet"),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
