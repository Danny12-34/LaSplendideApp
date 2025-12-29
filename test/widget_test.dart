import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final String label;
  final Function(String?) onSaved;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final bool readOnly;       // This was missing!
  final VoidCallback? onTap; // This was missing!
  final IconData? icon;      // This was missing!

  const CustomTextField({
    super.key,
    required this.label,
    required this.onSaved,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.readOnly = false,    // Set default value
    this.onTap,               // Optional
    this.icon,                // Optional
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        onSaved: onSaved,
        keyboardType: keyboardType,
        readOnly: readOnly,   // Link the parameter
        onTap: onTap,         // Link the parameter
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          suffixIcon: icon != null ? Icon(icon, color: Colors.blue[900]) : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          labelStyle: TextStyle(color: Colors.blue[900]),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.orange[800]!, width: 2),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        validator: (value) => value == null || value.isEmpty ? "Field required" : null,
      ),
    );
  }
}