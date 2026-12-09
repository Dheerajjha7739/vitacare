import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';

class PrescriptionCreateScreen extends StatefulWidget {
  final String patientId;
  final String appointmentId;

  const PrescriptionCreateScreen({super.key, required this.patientId, required this.appointmentId});

  @override
  State<PrescriptionCreateScreen> createState() => _PrescriptionCreateScreenState();
}

class _PrescriptionCreateScreenState extends State<PrescriptionCreateScreen> {
  final _medicinesController = TextEditingController();
  final _notesController = TextEditingController();

  Future<void> _generateAndUploadPdf() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("VistaCare Prescription", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 20),
              pw.Text("Date: ${DateTime.now().toString().substring(0, 10)}"),
              pw.SizedBox(height: 20),
              pw.Text("Medicines:", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Text(_medicinesController.text),
              pw.SizedBox(height: 20),
              pw.Text("Doctor's Notes:", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.Text(_notesController.text),
            ],
          );
        },
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/prescription_${widget.appointmentId}.pdf");
    await file.writeAsBytes(await pdf.save());

    // Upload to Firebase Storage (you can add storage service later)
    // For now, just save reference in Firestore
    await FirebaseFirestore.instance.collection('prescriptions').add({
      'appointmentId': widget.appointmentId,
      'patientId': widget.patientId,
      'pdfPath': file.path, // In real app, upload to Storage and save URL
      'createdAt': FieldValue.serverTimestamp(),
      'medicines': _medicinesController.text,
      'notes': _notesController.text,
    });

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Prescription saved!")));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Write Prescription")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _medicinesController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: "Medicines (dosage, frequency)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _notesController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Additional Notes / Advice",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _generateAndUploadPdf,
                child: const Text("Save & Send Prescription"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}