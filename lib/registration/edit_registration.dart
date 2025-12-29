import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/custom_textfield.dart';
import 'package:intl/intl.dart';

class EditRegistration extends StatefulWidget {
  final String docId;
  const EditRegistration({super.key, required this.docId});

  @override
  _EditRegistrationState createState() => _EditRegistrationState();
}

class _EditRegistrationState extends State<EditRegistration> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, dynamic> data = {};
  bool _isLoading = true;

  // Controllers for ALL fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _arrivalController = TextEditingController();
  final TextEditingController _departureController = TextEditingController();
  final TextEditingController _unitController = TextEditingController();
  final TextEditingController _rentController = TextEditingController();
  final TextEditingController _depositController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nationalityController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _passportController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _adultsController = TextEditingController();
  final TextEditingController _childrenController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchGuestData();
  }

  void _fetchGuestData() async {
    try {
      var doc = await FirebaseFirestore.instance.collection('registrations').doc(widget.docId).get();
      if (doc.exists) {
        var guestData = doc.data() as Map<String, dynamic>;
        setState(() {
          data.addAll(guestData);
          _nameController.text = (guestData['guest_name'] ?? "").toString();
          _arrivalController.text = (guestData['arrival_date'] ?? "").toString();
          _departureController.text = (guestData['departure_date'] ?? "").toString();
          _unitController.text = (guestData['appartment_unite'] ?? "").toString();
          _rentController.text = (guestData['rent'] ?? "").toString();
          _depositController.text = (guestData['deposites'] ?? "").toString();
          _emailController.text = (guestData['email_address'] ?? "").toString();
          _nationalityController.text = (guestData['nationalite'] ?? "").toString();
          _countryController.text = (guestData['country_residence'] ?? "").toString();
          _passportController.text = (guestData['passport_id'] ?? "").toString();
          _mobileController.text = (guestData['mobile_number'] ?? "").toString();
          _adultsController.text = (guestData['number_adults'] ?? "").toString();
          _childrenController.text = (guestData['number_child'] ?? "").toString();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  Future<void> _selectDate(BuildContext context, String fieldKey, TextEditingController controller) async {
    DateTime initial = DateTime.tryParse(controller.text) ?? DateTime.now();
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(colorScheme: ColorScheme.light(primary: Colors.blue[900]!)),
        child: child!,
      ),
    );

    if (picked != null) {
      setState(() {
        String formatted = DateFormat('yyyy-MM-dd').format(picked);
        data[fieldKey] = formatted;
        controller.text = formatted;
      });
    }
  }

  void updateData() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      try {
        await FirebaseFirestore.instance.collection('registrations').doc(widget.docId).update(data);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Updated Successfully"), backgroundColor: Colors.green));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(title: const Text("Edit Details"), backgroundColor: Colors.blue[900], foregroundColor: Colors.white),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(label: "Guest Name", controller: _nameController, onSaved: (v) => data['guest_name'] = v),
              Row(
                children: [
                  Expanded(child: GestureDetector(onTap: () => _selectDate(context, 'arrival_date', _arrivalController), child: AbsorbPointer(child: CustomTextField(label: "Arrival Date", controller: _arrivalController, onSaved: (v) => data['arrival_date'] = v)))),
                  const SizedBox(width: 10),
                  Expanded(child: GestureDetector(onTap: () => _selectDate(context, 'departure_date', _departureController), child: AbsorbPointer(child: CustomTextField(label: "Departure Date", controller: _departureController, onSaved: (v) => data['departure_date'] = v)))),
                ],
              ),
              CustomTextField(label: "Apartment Unit", controller: _unitController, onSaved: (v) => data['appartment_unite'] = v),
              CustomTextField(label: "Rent", controller: _rentController, onSaved: (v) => data['rent'] = double.tryParse(v!) ?? 0.0),
              CustomTextField(label: "Deposit", controller: _depositController, onSaved: (v) => data['deposites'] = double.tryParse(v!) ?? 0.0),
              CustomTextField(label: "Email", controller: _emailController, onSaved: (v) => data['email_address'] = v),
              CustomTextField(label: "Nationality", controller: _nationalityController, onSaved: (v) => data['nationalite'] = v),
              CustomTextField(label: "Country Residence", controller: _countryController, onSaved: (v) => data['country_residence'] = v),
              CustomTextField(label: "Passport ID", controller: _passportController, onSaved: (v) => data['passport_id'] = v),
              CustomTextField(label: "Mobile Number", controller: _mobileController, onSaved: (v) => data['mobile_number'] = v),
              CustomTextField(label: "Adults", controller: _adultsController, onSaved: (v) => data['number_adults'] = int.tryParse(v!) ?? 0),
              CustomTextField(label: "Children", controller: _childrenController, onSaved: (v) => data['number_child'] = int.tryParse(v!) ?? 0),
              const SizedBox(height: 30),
              SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: updateData, style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[900]), child: const Text("UPDATE", style: TextStyle(color: Colors.white)))),
            ],
          ),
        ),
      ),
    );
  }
}