import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AddAttendance extends StatefulWidget {
  final String? docId;
  final Map<String, dynamic>? existingData;

  const AddAttendance({super.key, this.docId, this.existingData});

  @override
  State<AddAttendance> createState() => _AddAttendanceState();
}

class _AddAttendanceState extends State<AddAttendance> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController dateCtrl = TextEditingController();
  final TextEditingController timeInCtrl = TextEditingController();
  final TextEditingController timeOutCtrl = TextEditingController();

  TimeOfDay? timeIn;
  TimeOfDay? timeOut;

  String shift = 'Day';
  String status = 'Absent';

  @override
  void initState() {
    super.initState();
    dateCtrl.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  // ================= DATE PICKER =================
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      dateCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  // ================= TIME PICKER =================
  Future<void> _pickTime(bool isTimeIn) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        if (isTimeIn) {
          timeIn = picked;
          timeInCtrl.text = picked.format(context);
        } else {
          timeOut = picked;
          timeOutCtrl.text = picked.format(context);
        }
        _calculateStatus();
      });
    }
  }

  // ================= STATUS LOGIC =================
  void _calculateStatus() {
    if (timeIn == null) {
      status = 'Absent';
      return;
    }

    int minutes = timeIn!.hour * 60 + timeIn!.minute;

    if (shift == 'Day') {
      status = minutes > 360 ? 'Late' : 'Present'; // after 6:00 AM
    } else {
      status = minutes > 1080 ? 'Late' : 'Present'; // after 6:00 PM
    }
  }

  // ================= SAVE =================
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'name': nameCtrl.text,
      'date': dateCtrl.text,
      'shift': shift,
      'time_in': timeInCtrl.text,
      'time_out': timeOutCtrl.text,
      'status': status,
      'timestamp': FieldValue.serverTimestamp(),
    };

    if (widget.docId == null) {
      await FirebaseFirestore.instance.collection('attendance').add(data);
    } else {
      await FirebaseFirestore.instance
          .collection('attendance')
          .doc(widget.docId)
          .update(data);
    }

    Navigator.pop(context);
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Attendance")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Guard Name"),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: dateCtrl,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Date",
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                onTap: _pickDate,
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: shift,
                items: const [
                  DropdownMenuItem(value: 'Day', child: Text('Day')),
                  DropdownMenuItem(value: 'Evening', child: Text('Evening')),
                ],
                onChanged: (v) {
                  shift = v!;
                  _calculateStatus();
                  setState(() {});
                },
                decoration: const InputDecoration(labelText: "Shift"),
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: timeInCtrl,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Time In",
                  suffixIcon: Icon(Icons.access_time),
                ),
                onTap: () => _pickTime(true),
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: timeOutCtrl,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Time Out",
                  suffixIcon: Icon(Icons.access_time),
                ),
                onTap: () => _pickTime(false),
              ),

              const SizedBox(height: 15),

              Chip(
                label: Text("Status: $status"),
                backgroundColor: status == 'Present'
                    ? Colors.green[100]
                    : status == 'Late'
                        ? Colors.orange[100]
                        : Colors.red[100],
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _save,
                child: const Text("SAVE"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
