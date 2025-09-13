// Import necessary packages from Flutter, Provider, and Firebase
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Public state variables
  User? _user;
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters to expose the private state
  User? get user => _user;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  bool get isSignedIn => _user != null;

  AuthProvider() {
    // Listen to Firebase Auth state changes
    _firebaseAuth.authStateChanges().listen(_onAuthStateChanged);
  }

  // Method to update the user state and notify listeners
  void _onAuthStateChanged(User? user) {
    _user = user;
    notifyListeners();
  }

  // Method to handle Google Sign-In
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        // User cancelled the sign-in process
        _setLoading(false);
        return false;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await _firebaseAuth.signInWithCredential(credential);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setLoading(false, errorMessage: e.message ?? 'An unknown error occurred.');
      return false;
    } catch (e) {
      _setLoading(false, errorMessage: e.toString());
      return false;
    }
  }

  // Method to handle email/password sign-in
  Future<bool> signInWithEmail(String email, String password) async {
    _setLoading(true);
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setLoading(false, errorMessage: e.message ?? 'An unknown error occurred.');
      return false;
    } catch (e) {
      _setLoading(false, errorMessage: e.toString());
      return false;
    }
  }

  // Method to handle sign-out
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    await _googleSignIn.signOut();
    _setLoading(false); // Reset state after sign out
  }

  // Helper method to manage loading and error states
  void _setLoading(bool value, {String errorMessage = ''}) {
    _isLoading = value;
    _errorMessage = errorMessage;
    notifyListeners();
  }
}