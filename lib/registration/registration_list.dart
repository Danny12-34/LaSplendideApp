import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'edit_registration.dart';
import 'view_registration.dart';

class RegistrationList extends StatelessWidget {
  final bool isReadOnly;

  const RegistrationList({super.key, this.isReadOnly = false});

  // 🔹 Calculate stay progress
  double _calculateProgress(String? arrivalStr, String? departureStr) {
    try {
      if (arrivalStr == null || departureStr == null) return 0.0;

      DateTime arrival = DateTime.parse(arrivalStr);
      DateTime departure = DateTime.parse(departureStr);
      DateTime today = DateTime.now();

      int totalDays = departure.difference(arrival).inDays;
      int daysPassed = today.difference(arrival).inDays;

      if (totalDays <= 0) return 1.0;
      return (daysPassed / totalDays).clamp(0.0, 1.0);
    } catch (e) {
      return 0.0;
    }
  }

  // 🔹 Delete confirmation dialog
  void _confirmDelete(BuildContext context, String docId, String guestName) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Registration"),
        content: Text("Delete record for $guestName?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("CANCEL"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('registrations')
                  .doc(docId)
                  .delete();

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Deleted successfully"),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            },
            child: const Text("DELETE", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Guest Registrations"),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('registrations')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Something went wrong"));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.orange),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No guests registered yet"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];
              var reg = doc.data() as Map<String, dynamic>;

              String name = reg['guest_name'] ?? "Unknown Guest";
              String unit = reg['appartment_unite'] ?? "N/A";
              double progress = _calculateProgress(
                reg['arrival_date'],
                reg['departure_date'],
              );

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🔹 HEADER
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0D47A1),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  "Unit: $unit",
                                  style: TextStyle(
                                      color: Colors.grey[700], fontSize: 14),
                                ),
                              ],
                            ),
                          ),

                          // 🔹 ACTION BUTTONS
                          Row(
                            children: [
                              // 👁 VIEW (always)
                              IconButton(
                                icon: const Icon(Icons.visibility,
                                    color: Colors.green),
                                tooltip: "View Details",
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ViewRegistration(docId: doc.id),
                                    ),
                                  );
                                },
                              ),

                              // ✏️ EDIT + 🗑 DELETE (Admin only)
                              if (!isReadOnly) ...[
                                IconButton(
                                  icon: const Icon(Icons.edit_note,
                                      color: Colors.blue),
                                  tooltip: "Edit",
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            EditRegistration(docId: doc.id),
                                      ),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_forever,
                                      color: Colors.redAccent),
                                  tooltip: "Delete",
                                  onPressed: () =>
                                      _confirmDelete(context, doc.id, name),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),

                      const Divider(height: 20),

                      // 🔹 PROGRESS
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Stay Progress",
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey[600]),
                          ),
                          Text(
                            "${(progress * 100).toInt()}%",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.grey[200],
                        color: Colors.orange[800],
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(5),
                      ),

                      const SizedBox(height: 12),

                      // 🔹 DATES
                      Row(
                        children: [
                          const Icon(Icons.calendar_month,
                              size: 16, color: Colors.grey),
                          const SizedBox(width: 6),
                          Text(
                            "${reg['arrival_date'] ?? 'N/A'}  →  ${reg['departure_date'] ?? 'N/A'}",
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
