// lib/screens/patient/prescription_view_screen.dart
import 'package:flutter/material.dart';
// In real app, use flutter_pdfview or syncfusion_pdfviewer to show PDF

class PrescriptionViewScreen extends StatelessWidget {
  final Map<String, dynamic> prescription;

  const PrescriptionViewScreen({super.key, required this.prescription});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Prescription")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Medicines", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(prescription['medicines'] ?? "No medicines listed"),
            const SizedBox(height: 20),
            const Text("Doctor's Notes", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(prescription['notes'] ?? "No notes"),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              icon: const Icon(Icons.download),
              label: const Text("Download PDF"),
              onPressed: () {
                // Download logic
              },
            ),
          ],
        ),
      ),
    );
  }
}