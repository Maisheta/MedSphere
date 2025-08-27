import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Future<String?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return 'No user found for that email.';
      } else if (e.code == 'wrong-password') {
        return 'Wrong password provided.';
      } else {
        return e.message;
      }
    } catch (e) {
      return 'Login failed. Please try again.';
    }
  }

  Future<String?> registerUser({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String role,
    String? specialty,
    String? medicalHistory,
    String? medications,
  }) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password.trim(),
          );

      String uid = userCredential.user!.uid;
      bool isDoctor = role == 'doctor';

      await _firestore.collection('users').doc(uid).set({
        'firstName': firstName.trim(),
        'lastName': lastName.trim(),
        'email': email.trim(),
        'role': role,
        'isDoctor': isDoctor,
        'specialty': role == 'doctor' ? specialty?.trim() : null,
        'medicalHistory': role == 'patient' ? medicalHistory?.trim() : null,
        'medications': role == 'patient' ? medications?.trim() : null,
        'createdAt': Timestamp.now(),
      });

      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        return 'Email already in use';
      } else if (e.code == 'weak-password') {
        return 'Password is too weak';
      } else {
        return e.message;
      }
    } catch (e) {
      return 'Something went wrong';
    }
  }
}
