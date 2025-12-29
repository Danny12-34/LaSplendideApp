import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_attendance.dart';

class GuardDetailPage extends StatelessWidget {
  final String guardName;
  final bool isReadOnly; // <-- Add read-only flag

  const GuardDetailPage({
    super.key,
    required this.guardName,
    this.isReadOnly = false,
  });

  Color _statusColor(String status) {
    if (status == 'Present') return Colors.green;
    if (status == 'Late') return Colors.orange;
    return Colors.red;
  }

  void _delete(BuildContext context, String id) async {
    await FirebaseFirestore.instance
        .collection('attendance')
        .doc(id)
        .delete();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Record deleted")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Guard: $guardName"),
        backgroundColor: const Color(0xFF0D47A1),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('attendance')
            .where('name', isEqualTo: guardName)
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

          var docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No records for this guard"));
          }

          // Sort by timestamp
          docs.sort((a, b) {
            final ta = a['timestamp'];
            final tb = b['timestamp'];
            if (ta == null || tb == null) return 0;
            return (tb as Timestamp).compareTo(ta as Timestamp);
          });

          // Statistics
          int present = 0, late = 0, absent = 0;
          for (var d in docs) {
            final status = d['status'];
            if (status == 'Present') present++;
            else if (status == 'Late') late++;
            else absent++;
          }

          final total = docs.length;
          final presentPct = present / total;
          final latePct = late / total;
          final absentPct = absent / total;
          final overallScore = ((present * 1.0) + (late * 0.5)) / total;

          return Column(
            children: [
              // Statistics Card
              Card(
                margin: const EdgeInsets.all(12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Attendance Statistics",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _progressRow("Present", present, presentPct, Colors.green),
                      _progressRow("Late", late, latePct, Colors.orange),
                      _progressRow("Absent", absent, absentPct, Colors.red),
                      const Divider(height: 25),
                      const Text(
                        "Overall Performance",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: overallScore,
                        minHeight: 10,
                        backgroundColor: Colors.grey.shade300,
                        valueColor:
                            const AlwaysStoppedAnimation(Colors.blue),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "${(overallScore * 100).toStringAsFixed(1)}%",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),

              // Attendance List
              Expanded(
                child: ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      child: ListTile(
                        title: Text(data['date'] ?? ''),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Shift: ${data['shift']}"),
                            Text(
                                "Time: ${data['time_in'] ?? '--'} → ${data['time_out'] ?? '--'}"),
                            const SizedBox(height: 5),
                            Chip(
                              label: Text(data['status']),
                              backgroundColor: _statusColor(data['status'])
                                  .withOpacity(.2),
                            ),
                          ],
                        ),
                        trailing: isReadOnly
                            ? null // hide edit/delete for manager
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit,
                                        color: Colors.blue),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => AddAttendance(
                                            docId: doc.id,
                                            existingData: data,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () => _delete(context, doc.id),
                                  ),
                                ],
                              ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: isReadOnly
          ? null
          : FloatingActionButton(
              backgroundColor: const Color(0xFF0D47A1),
              child: const Icon(Icons.add),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      AddAttendance(existingData: {'name': guardName}),
                ),
              ),
            ),
    );
  }

  Widget _progressRow(String label, int count, double value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$label: $count"),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: value,
            minHeight: 8,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation(color),
          ),
          const SizedBox(height: 2),
          Text("${(value * 100).toStringAsFixed(1)}%"),
        ],
      ),
    );
  }
}
