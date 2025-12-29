import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AddRegistration extends StatefulWidget {
  const AddRegistration({super.key});

  @override
  State<AddRegistration> createState() => _AddRegistrationState();
}

class _AddRegistrationState extends State<AddRegistration> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _guestNameCtrl = TextEditingController();
  final TextEditingController _arrivalDateCtrl = TextEditingController();
  final TextEditingController _departureDateCtrl = TextEditingController();
  final TextEditingController _apartmentUnitCtrl = TextEditingController();
  final TextEditingController _rentCtrl = TextEditingController();
  final TextEditingController _depositCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _nationalityCtrl = TextEditingController();
  final TextEditingController _countryCtrl = TextEditingController();
  final TextEditingController _passportCtrl = TextEditingController();
  final TextEditingController _mobileCtrl = TextEditingController();
  final TextEditingController _adultsCtrl = TextEditingController();
  final TextEditingController _childrenCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _arrivalDateCtrl.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _departureDateCtrl.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  Future<void> _pickDate(TextEditingController controller) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _saveRegistration() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'guest_name': _guestNameCtrl.text,
      'arrival_date': _arrivalDateCtrl.text,
      'departure_date': _departureDateCtrl.text,
      'apartment_unit': _apartmentUnitCtrl.text,
      'rent': _rentCtrl.text,
      'deposit': _depositCtrl.text,
      'email_address': _emailCtrl.text,
      'nationality': _nationalityCtrl.text,
      'country_residence': _countryCtrl.text,
      'passport_id': _passportCtrl.text,
      'mobile_number': _mobileCtrl.text,
      'number_adults': _adultsCtrl.text,
      'number_child': _childrenCtrl.text,
      'timestamp': FieldValue.serverTimestamp(),
    };

    try {
      await FirebaseFirestore.instance.collection('registrations').add(data);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Registration saved successfully")),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Registration"),
        backgroundColor: Colors.blue.shade900,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Guest Name
              TextFormField(
                controller: _guestNameCtrl,
                decoration: const InputDecoration(labelText: "Guest Name"),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 10),

              // Arrival Date
              TextFormField(
                controller: _arrivalDateCtrl,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Arrival Date",
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                onTap: () => _pickDate(_arrivalDateCtrl),
              ),
              const SizedBox(height: 10),

              // Departure Date
              TextFormField(
                controller: _departureDateCtrl,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: "Departure Date",
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                onTap: () => _pickDate(_departureDateCtrl),
              ),
              const SizedBox(height: 10),

              // Apartment Unit
              TextFormField(
                controller: _apartmentUnitCtrl,
                decoration: const InputDecoration(labelText: "Apartment Unit"),
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 10),

              // Rent
              TextFormField(
                controller: _rentCtrl,
                decoration: const InputDecoration(labelText: "Rent"),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.isEmpty ? "Required" : null,
              ),
              const SizedBox(height: 10),

              // Deposit
              TextFormField(
                controller: _depositCtrl,
                decoration: const InputDecoration(labelText: "Deposit"),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),

              // Email
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(labelText: "Email Address"),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),

              // Nationality
              TextFormField(
                controller: _nationalityCtrl,
                decoration: const InputDecoration(labelText: "Nationality"),
              ),
              const SizedBox(height: 10),

              // Country of Residence
              TextFormField(
                controller: _countryCtrl,
                decoration: const InputDecoration(labelText: "Country of Residence"),
              ),
              const SizedBox(height: 10),

              // Passport ID
              TextFormField(
                controller: _passportCtrl,
                decoration: const InputDecoration(labelText: "Passport ID"),
              ),
              const SizedBox(height: 10),

              // Mobile Number
              TextFormField(
                controller: _mobileCtrl,
                decoration: const InputDecoration(labelText: "Mobile Number"),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 10),

              // Number of Adults
              TextFormField(
                controller: _adultsCtrl,
                decoration: const InputDecoration(labelText: "Number of Adults"),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),

              // Number of Children
              TextFormField(
                controller: _childrenCtrl,
                decoration: const InputDecoration(labelText: "Number of Children"),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveRegistration,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade800,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    "SAVE REGISTRATION",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
