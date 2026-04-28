// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Ambil user yang sedang login
  User? get currentUser => _auth.currentUser;

  // Stream perubahan status login
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Register dengan email & password
  Future<String?> register(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return null; // null = sukses, tidak ada error
    } on FirebaseAuthException catch (e) {
      // Terjemahkan kode error Firebase ke bahasa Indonesia
      switch (e.code) {
        case 'email-already-in-use':
          return 'Email ini sudah terdaftar!';
        case 'invalid-email':
          return 'Format email tidak valid!';
        case 'weak-password':
          return 'Password minimal 6 karakter!';
        default:
          return 'Terjadi kesalahan, coba lagi.';
      }
    }
  }

  // Login dengan email & password
  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return null; // null = sukses
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return 'Email tidak terdaftar!';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email atau password salah!';
        case 'invalid-email':
          return 'Format email tidak valid!';
        default:
          return 'Terjadi kesalahan, coba lagi.';
      }
    }
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }
}