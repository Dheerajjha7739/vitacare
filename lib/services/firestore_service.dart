import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Map<String, dynamic>>> getDoctors() {
    return _db.collection('users')
        .where('role', isEqualTo: 'doctor')
        .where('isApproved', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Stream<List<Map<String, dynamic>>> getDoctorsBySpecialty(String specialty) {
    return _db.collection('users')
        .where('role', isEqualTo: 'doctor')
        .where('specialization', isEqualTo: specialty)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }
}