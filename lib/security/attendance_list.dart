import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_attendance.dart';
import 'guard_detail.dart';

class AttendanceList extends StatelessWidget {
  final bool isReadOnly; // <-- add read-only flag
  const AttendanceList({super.key, this.isReadOnly = false});

  Color _statusColor(String status) {
    if (status == 'Present') return Colors.green;
    if (status == 'Late') return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Attendance Records"),
        backgroundColor: const Color(0xFF0D47A1),
      ),
      floatingActionButton: isReadOnly
          ? null // hide button for manager
          : FloatingActionButton(
              backgroundColor: const Color(0xFF0D47A1),
              child: const Icon(Icons.add),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddAttendance()),
              ),
            ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('attendance')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString(),
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No attendance records found"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(data['name'] ?? 'Unknown'),
                  subtitle: Text("${data['date']} • ${data['shift']}"),
                  trailing: Chip(
                    label: Text(data['status'] ?? 'Absent'),
                    backgroundColor:
                        _statusColor(data['status'] ?? 'Absent')
                            .withOpacity(.2),
                  ),
                  onTap: () {
                    // Allow viewing details even in read-only mode
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            GuardDetailPage(guardName: data['name']),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
