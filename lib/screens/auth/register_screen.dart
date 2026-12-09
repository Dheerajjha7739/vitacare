import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:vistacare/providers/auth_provider.dart';
import 'package:vistacare/screens/patient/patient_home_screen.dart';
import 'package:vistacare/screens/doctor/doctor_dashboard_screen.dart';
import 'package:vistacare/widgets/custom_button.dart';
import 'package:vistacare/providers/auth_provider.dart';
import 'package:vistacare/providers/auth_provider.dart' show VistaCareAuthProvider;

class RegisterScreen extends StatefulWidget {
  final String role;

  const RegisterScreen({super.key, required this.role});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _licenseController = TextEditingController();
  final _specializationController = TextEditingController();

  bool _isObscure = true;
  bool _isLoading = false;

  Future<void> _registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Create user with Firebase Auth
      UserCredential result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      User? user = result.user;
      if (user == null) throw "User creation failed";

      // Prepare user data
      Map<String, dynamic> userData = {
        'fullName': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'role': widget.role,
        'createdAt': FieldValue.serverTimestamp(),
        'isApproved': widget.role == 'patient' ? true : false, // Auto-approve patients
      };

      // Add doctor-specific fields
      if (widget.role == 'doctor') {
        userData.addAll({
          'licenseNumber': _licenseController.text.trim(),
          'specialization': _specializationController.text.trim(),
          'rating': 0.0,
          'totalConsultations': 0,
        });
      }

      // Save to Firestore
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set(userData);

      // Update AuthProvider state
      final authProvider = Provider.of<VistaCareAuthProvider>(context, listen: false);
      authProvider.setUser(user, widget.role, widget.role == 'patient');

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.role == 'doctor'
              ? "Registration successful! Waiting for admin approval."
              : "Registration successful! Welcome to VistaCare."),
          backgroundColor: Colors.green,
        ),
      );

      // Redirect to dashboard
      if (widget.role == 'patient') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const PatientHomeScreen()),
        );
      } else {
        // Doctor: go to dashboard only if approved (currently false, so show message)
        // You can redirect to a "Pending Approval" screen later
        Navigator.popUntil(context, (route) => route.isFirst); // Back to login
      }
    } on FirebaseAuthException catch (e) {
      String message;
      if (e.code == 'weak-password') {
        message = 'Password is too weak.';
      } else if (e.code == 'email-already-in-use') {
        message = 'Email already registered.';
      } else {
        message = e.message ?? 'Registration failed';
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sign Up")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Create ${widget.role == 'patient' ? 'Patient' : 'Doctor'} Account",
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 30),

                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: "Full Name", prefixIcon: Icon(Icons.person)),
                  validator: (v) => v!.isEmpty ? "Required" : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: "Email", prefixIcon: Icon(Icons.email)),
                  validator: (v) => v!.isEmpty || !v.contains('@') ? "Valid email required" : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: "Phone Number", prefixIcon: Icon(Icons.phone)),
                  validator: (v) => v!.isEmpty ? "Required" : null,
                ),
                const SizedBox(height: 16),

                if (widget.role == 'doctor') ...[
                  TextFormField(
                    controller: _licenseController,
                    decoration: const InputDecoration(labelText: "Medical License Number", prefixIcon: Icon(Icons.card_membership)),
                    validator: (v) => v!.isEmpty ? "Required" : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _specializationController,
                    decoration: const InputDecoration(labelText: "Specialization", prefixIcon: Icon(Icons.medical_services)),
                    validator: (v) => v!.isEmpty ? "Required" : null,
                  ),
                  const SizedBox(height: 16),
                ],

                TextFormField(
                  controller: _passwordController,
                  obscureText: _isObscure,
                  decoration: InputDecoration(
                    labelText: "Password",
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(_isObscure ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _isObscure = !_isObscure),
                    ),
                  ),
                  validator: (v) => v!.length < 6 ? "Minimum 6 characters" : null,
                ),
                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  child: CustomButton(
                    text: "Sign Up",
                    isLoading: _isLoading,
                    onPressed: _registerUser,
                  ),
                ),

                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Already have an account? "),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Login"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _licenseController.dispose();
    _specializationController.dispose();
    super.dispose();
  }
}