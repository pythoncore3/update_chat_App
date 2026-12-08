
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Sign In
  Future<void> signInWithEmailAndPass({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('Login successful: ${credential.user!.uid}');
    } on FirebaseAuthException catch (e) {
      print('Auth Error: ${e.message}');
    } catch (e) {
      print('Error: $e');
    }
  }

  // Sign Up
  Future<void> createUserWithEmailAndPass({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user!;

      await _firestore.collection('Users').doc(user.uid).set({
        'email': user.email,
        'uid': user.uid,
      });

      print('Signup successful: ${user.uid}');
    } on FirebaseAuthException catch (e) {
      print('Auth Error: ${e.message}');
    } catch (e) {
      print('Firestore Error: $e');
    }
  }
}
