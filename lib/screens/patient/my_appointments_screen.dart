// lib/screens/patient/my_appointments_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:vistacare/providers/auth_provider.dart';

class MyAppointmentsScreen extends StatelessWidget {
  const MyAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = Provider.of<VistaCareAuthProvider>(context).user?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("My Appointments")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('appointments')
            .where('patientId', isEqualTo: userId)
            .orderBy('date', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final appointments = snapshot.data!.docs;

          return ListView.builder(
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              final apt = appointments[index].data() as Map<String, dynamic>;
              return ListTile(
                title: Text("Dr. ${apt['doctorName']}"),
                subtitle: Text("${apt['date']} at ${apt['time']}"),
                trailing: Text(apt['status']),
                onTap: () {
                  if (apt['status'] == 'completed') {
                    // Show prescription if available
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}