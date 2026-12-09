import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vistacare/providers/auth_provider.dart';
import 'package:vistacare/screens/auth/onboarding_screen.dart';
import 'package:vistacare/screens/doctor/doctor_dashboard_screen.dart';
import 'package:vistacare/screens/patient/patient_home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      final authProvider = Provider.of<VistaCareAuthProvider>(context, listen: false);
      authProvider.checkCurrentUser().then((_) {
        if (authProvider.isLoggedIn) {
          if (authProvider.role == 'patient') {
            Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const PatientHomeScreen()));
          } else if (authProvider.role == 'doctor' && authProvider.isDoctorApproved) {
            Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const DoctorDashboardScreen()));
          } else {
            Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const OnboardingScreen()));
          }
        } else {
          Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (_) => const OnboardingScreen()));
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF00A86B),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/Doctor1.jpg', width: 120), // Add  logo
            const SizedBox(height: 20),
            const Text('VistaCare', style: TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}