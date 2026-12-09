import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:vistacare/services/auth_service.dart';

class VistaCareAuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  String? _role;
  bool _isDoctorApproved = false;
  bool _isLoading = false;

  User? get user => _user;
  String? get role => _role;
  bool get isDoctorApproved => _isDoctorApproved;
  bool get isLoggedIn => _user != null;
  bool get isLoading => _isLoading;

  VistaCareAuthProvider() {
    _authService.authStateChanges.listen((User? user) {
      _user = user;
      if (user != null) {
        _loadUserData(user.uid);
      } else {
        _role = null;
        _isDoctorApproved = false;
      }
      notifyListeners();
    });
  }

  Future<void> _loadUserData(String uid) async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        _role = data['role'] as String?;
        _isDoctorApproved = data['isApproved'] ?? false;
      } else {
        _role = null;
        _isDoctorApproved = false;
      }
      notifyListeners();
    } catch (e) {
      debugPrint("Error loading user data: $e");
    }
  }

  // Check current user on app start
  Future<void> checkCurrentUser() async {
    _user = FirebaseAuth.instance.currentUser;
    if (_user != null) {
      await _loadUserData(_user!.uid);
    }
    notifyListeners();
  }

  // Login with Email
  Future<void> loginWithEmail(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      _user = await _authService.signInWithEmail(email, password);
      if (_user != null) {
        await _loadUserData(_user!.uid);
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Google Login - FULLY FIXED & SUPPORTS ROLE
  Future<void> loginWithGoogle({
    required GoogleSignInAccount googleUser,
    required GoogleSignInAuthentication googleAuth,
    required String selectedRole, // 'patient' or 'doctor' from LoginScreen
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Create Firebase credential from Google
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase
      final UserCredential result = await FirebaseAuth.instance.signInWithCredential(credential);
      _user = result.user;

      if (_user != null) {
        // Check if user already exists in Firestore
        final DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(_user!.uid)
            .get();

        if (!doc.exists) {
          // New user — create profile with selected role
          await FirebaseFirestore.instance.collection('users').doc(_user!.uid).set({
            'fullName': googleUser.displayName ?? 'User',
            'email': googleUser.email,
            'photoUrl': googleUser.photoUrl,
            'phone': '',
            'role': selectedRole,
            'createdAt': FieldValue.serverTimestamp(),
            'isApproved': selectedRole == 'patient' ? true : false, // Doctors need approval
          });
        }

        // Load role and approval status
        await _loadUserData(_user!.uid);
      }
    } catch (e) {
      debugPrint("Google Sign-In Error: $e");
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // *** THIS WAS MISSING — NOW ADDED ***
  void setUser(User user, String role, bool approved) {
    _user = user;
    _role = role;
    
    _isDoctorApproved = approved;
    notifyListeners();
  }

  // Sign Out
  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    _role = null;
    _isDoctorApproved = false;
    notifyListeners();
  }
}