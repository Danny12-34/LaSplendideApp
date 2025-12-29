import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ViewRegistration extends StatelessWidget {
  final String docId;

  const ViewRegistration({super.key, required this.docId});

  Widget _row(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.blue)),
          ),
          Expanded(
            child: Text(value?.toString() ?? "N/A"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Guest Details"),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('registrations')
            .doc(docId)
            .get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var g = snapshot.data!.data() as Map<String, dynamic>;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        g['guest_name'] ?? 'Guest',
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue),
                      ),
                    ),
                    const Divider(height: 30),

                    _row("Arrival Date", g['arrival_date']),
                    _row("Departure Date", g['departure_date']),
                    _row("Apartment Unit", g['appartment_unite']),
                    _row("Rent", g['rent']),
                    _row("Deposit", g['deposites']),
                    _row("Email", g['email_address']),
                    _row("Nationality", g['nationalite']),
                    _row("Country Residence", g['country_residence']),
                    _row("Passport ID", g['passport_id']),
                    _row("Mobile Number", g['mobile_number']),
                    _row("Adults", g['number_adults']),
                    _row("Children", g['number_child']),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
