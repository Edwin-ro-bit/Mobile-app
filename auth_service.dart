import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import 'dart:io';
import '../../domain/models/user_model.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const int _maxRetries = 3;
  static const Duration _retryDelay = Duration(seconds: 2);
  static const Duration _timeout = Duration(seconds: 30);

  Stream<UserModel?> get authStateChanges {
    return _firebaseAuth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;

      try {
        final doc = await _firestore
            .collection('users')
            .doc(firebaseUser.uid)
            .get();
        if (doc.exists) {
          return UserModel.fromMap(doc.data() as Map<String, dynamic>);
        }
      } catch (_) {
        return null;
      }
      return null;
    });
  }

  bool isValidStudentEmail(String email) {
    final normalized = email.trim().toLowerCase();
    return normalized.endsWith('@gmail.com');
  }

  Future<UserModel> registerWithEmail({
    required String name,
    required String university,
    required String universityId,
    required String email,
    required String password,
    String? photoUrl,
    String? phone,
    String? studentId,
  }) async {
    if (!isValidStudentEmail(email)) {
      throw ArgumentError('Email must be a Gmail address (@gmail.com)');
    }

    int retryCount = 0;
    Exception? lastError;

    while (retryCount < _maxRetries) {
      try {
        // Create Firebase Auth user with timeout
        final userCredential = await _firebaseAuth
            .createUserWithEmailAndPassword(
              email: email.trim().toLowerCase(),
              password: password,
            )
            .timeout(
              _timeout,
              onTimeout: () =>
                  throw TimeoutException('Registration auth timeout'),
            );

        final uid = userCredential.user!.uid;

        // Create user profile in Firestore with timeout
        final userModel = UserModel(
          uid: uid,
          name: name.trim(),
          university: university.trim(),
          universityId: universityId.trim(),
          email: email.trim().toLowerCase(),
          phone: phone?.trim(),
          photoUrl: photoUrl,
          studentId: studentId?.trim(),
        );

        await _firestore
            .collection('users')
            .doc(uid)
            .set(userModel.toMap())
            .timeout(
              _timeout,
              onTimeout: () =>
                  throw TimeoutException('Registration firestore timeout'),
            );

        return userModel;
      } on FirebaseAuthException catch (e) {
        // Don't retry on validation errors
        if (e.code == 'email-already-in-use' ||
            e.code == 'invalid-email' ||
            e.code == 'weak-password') {
          throw Exception('Registration error: ${e.message}');
        }
        lastError = Exception('FirebaseAuth error: ${e.message}');
      } on SocketException catch (e) {
        lastError = Exception('Network connection error: ${e.message}');
      } on TimeoutException {
        lastError = Exception('Connection timeout - please try again');
      } catch (e) {
        lastError = Exception('Unexpected error: $e');
      }

      retryCount++;
      if (retryCount < _maxRetries) {
        await Future.delayed(_retryDelay);
      }
    }

    throw lastError ??
        Exception('Registration failed after $_maxRetries attempts');
  }

  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (!isValidStudentEmail(email)) {
      throw ArgumentError('Email must be a Gmail address (@gmail.com)');
    }

    int retryCount = 0;
    Exception? lastError;

    while (retryCount < _maxRetries) {
      try {
        final userCredential = await _firebaseAuth
            .signInWithEmailAndPassword(
              email: email.trim().toLowerCase(),
              password: password,
            )
            .timeout(
              _timeout,
              onTimeout: () => throw TimeoutException('Sign in auth timeout'),
            );

        final uid = userCredential.user!.uid;
        final doc = await _firestore
            .collection('users')
            .doc(uid)
            .get()
            .timeout(
              _timeout,
              onTimeout: () =>
                  throw TimeoutException('Sign in firestore timeout'),
            );

        if (doc.exists) {
          return UserModel.fromMap(doc.data() as Map<String, dynamic>);
        } else {
          throw Exception('User profile not found');
        }
      } on FirebaseAuthException catch (e) {
        // Don't retry on validation errors
        if (e.code == 'user-not-found' ||
            e.code == 'wrong-password' ||
            e.code == 'invalid-email') {
          throw Exception('Sign in error: ${e.message}');
        }
        lastError = Exception('FirebaseAuth error: ${e.message}');
      } on SocketException catch (e) {
        lastError = Exception('Network connection error: ${e.message}');
      } on TimeoutException {
        lastError = Exception('Connection timeout - please try again');
      } catch (e) {
        lastError = Exception('Unexpected error: $e');
      }

      retryCount++;
      if (retryCount < _maxRetries) {
        await Future.delayed(_retryDelay);
      }
    }

    throw lastError ?? Exception('Sign in failed after $_maxRetries attempts');
  }

  Future<void> sendPhoneVerification({
    required String phoneNumber,
    required void Function(dynamic credential) onVerificationCompleted,
    required void Function(dynamic exception) onVerificationFailed,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String verificationId) onCodeAutoRetrievalTimeout,
  }) async {
    try {
      await _firebaseAuth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: onVerificationCompleted,
        verificationFailed: onVerificationFailed,
        codeSent: onCodeSent,
        codeAutoRetrievalTimeout: onCodeAutoRetrievalTimeout,
      );
    } catch (e) {
      throw Exception('Phone verification failed: $e');
    }
  }

  Future<UserModel> signInWithPhoneCredential({
    required dynamic credential,
    required String name,
    required String university,
    required String universityId,
    required String studentId,
  }) async {
    try {
      final userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );
      final uid = userCredential.user!.uid;
      final phoneNumber = userCredential.user!.phoneNumber ?? '';

      // Create user profile in Firestore
      final userModel = UserModel(
        uid: uid,
        name: name.trim(),
        university: university.trim(),
        universityId: universityId.trim(),
        email: 'phone_$uid@ac.tz',
        phone: phoneNumber,
        photoUrl: null,
        studentId: studentId.trim(),
      );

      await _firestore.collection('users').doc(uid).set(userModel.toMap());
      return userModel;
    } catch (e) {
      throw Exception('Phone sign in failed: $e');
    }
  }

  Future<UserModel> getCurrentUserProfile() async {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) {
      throw Exception('No authenticated user');
    }

    try {
      final doc = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      } else {
        throw Exception('User profile not found');
      }
    } catch (e) {
      throw Exception('Failed to get user profile: $e');
    }
  }

  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: $e');
    }
  }
}
