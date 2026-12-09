import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:vistacare/providers/auth_provider.dart' show VistaCareAuthProvider;
import 'package:vistacare/screens/patient/patient_home_screen.dart';
import 'package:vistacare/screens/doctor/doctor_dashboard_screen.dart';
import 'package:vistacare/screens/auth/login_screen.dart'; // Add this import for doctor redirect
import 'package:vistacare/widgets/custom_button.dart';

class OTPVerificationScreen extends StatefulWidget {
  final String verificationId;
  final String phoneNumber;
  final String name;
  final String role;
  final String licenseNumber;
  final String specialization;

  const OTPVerificationScreen({
    super.key,
    required this.verificationId,
    required this.phoneNumber,
    required this.name,
    required this.role,
    this.licenseNumber = '',
    this.specialization = '',
  });

  @override
  State<OTPVerificationScreen> createState() => _OTPVerificationScreenState();
}

class _OTPVerificationScreenState extends State<OTPVerificationScreen> {
  final _otpController = TextEditingController();
  bool _isLoading = false;

  Future<void> _verifyOTP() async {
    if (_otpController.text.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter 6-digit OTP")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: widget.verificationId,
        smsCode: _otpController.text.trim(),
      );

      UserCredential result = await FirebaseAuth.instance.signInWithCredential(credential);
      User? user = result.user;

      if (user != null) {
        // Save user data to Firestore
        Map<String, dynamic> userData = {
          'fullName': widget.name,
          'phone': widget.phoneNumber,
          'role': widget.role,
          'createdAt': FieldValue.serverTimestamp(),
          'isApproved': widget.role == 'patient' ? true : false,
        };

        if (widget.role == 'doctor') {
          userData.addAll({
            'licenseNumber': widget.licenseNumber,
            'specialization': widget.specialization,
            'rating': 0.0,
            'totalConsultations': 0,
          });
        }

        await FirebaseFirestore.instance.collection('users').doc(user.uid).set(userData);

        // Update AuthProvider
        final authProvider = Provider.of<VistaCareAuthProvider>(context, listen: false);
        authProvider.setUser(user, widget.role, widget.role == 'patient');

        // SUCCESS: Clean navigation to correct screen
        if (widget.role == 'patient') {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const PatientHomeScreen()),
                (route) => false,
          );
        } else {
          // Doctor: Show message and redirect to login
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Registration successful! Waiting for admin approval."),
              backgroundColor: Colors.green,
            ),
          );

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen(role: '',)), // Your login screen
                (route) => false,
          );
        }
      }
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Invalid OTP")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verify OTP")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Enter 6-digit OTP sent to\n+91${widget.phoneNumber}",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32, letterSpacing: 16),
              decoration: const InputDecoration(
                hintText: "------",
                counterText: "",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 50),
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                text: "Verify OTP",
                isLoading: _isLoading,
                onPressed: _verifyOTP,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }
}