import 'package:flutter/material.dart';

class DoctorListScreen extends StatelessWidget {
  final String specialty;

  const DoctorListScreen({super.key, required this.specialty});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("$specialty Doctors")),
      body: const Center(child: Text("List of doctors will appear here (connected to Firestore later)")),
    );
  }
}