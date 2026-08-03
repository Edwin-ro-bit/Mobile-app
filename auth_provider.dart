import 'package:flutter/material.dart';
import '../../domain/models/user_model.dart';
import '../../data/services/auth_service.dart';

const bool _debugAuthProvider = false;

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  bool _isSignedIn = false;

  UserModel user = UserModel(
    uid: '',
    name: '',
    university: '',
    universityId: '',
    email: '',
    phone: null,
    photoUrl: null,
    rating: 0.0,
    totalRatings: 0,
    studentId: null,
    isVerified: false,
    status: 'active',
    isAdmin: false,
    purchaseCount: 0,
    totalSpent: 0,
  );
  bool loading = false;
  String? errorMessage;

  bool get isSignedIn => _isSignedIn;

  AuthProvider() {
    if (_debugAuthProvider) {
      // Debug: auth provider initialization
    }
    _initializeAuthState();
  }

  void _initializeAuthState() {
    if (_debugAuthProvider) {
      // Debug: auth state change setup
    }
    _authService.authStateChanges.listen(
      (userModel) {
        if (_debugAuthProvider) {}
        if (userModel != null) {
          if (_debugAuthProvider) {}
          user = userModel;
          _isSignedIn = true;
        } else {
          if (_debugAuthProvider) {}
          user = UserModel(
            uid: '',
            name: '',
            university: '',
            universityId: '',
            email: '',
            phone: null,
            photoUrl: null,
            rating: 0.0,
            totalRatings: 0,
            studentId: null,
            isVerified: false,
            status: 'active',
            isAdmin: false,
            purchaseCount: 0,
            totalSpent: 0,
          );
          _isSignedIn = false;
        }
        notifyListeners();
      },
      onError: (error) {
        if (_debugAuthProvider) {}
      },
    );
  }

  void updateUserProfile({
    required String name,
    required String university,
    required String email,
    String? phone,
    String? studentId,
  }) {
    user = user.copyWith(
      name: name,
      university: university,
      universityId: university,
      email: email.trim().toLowerCase(),
      phone: phone?.trim().isEmpty == true ? null : phone?.trim(),
      studentId: studentId?.trim().isEmpty == true ? null : studentId?.trim(),
    );
    notifyListeners();
  }

  Future<void> signInWithEmail(String email, String password) async {
    try {
      loading = true;
      errorMessage = null;
      notifyListeners();

      // Call Firebase sign in
      final userModel = await _authService.signInWithEmail(
        email: email,
        password: password,
      );

      // Update local state
      user = userModel;
      _isSignedIn = true;
      loading = false;
      errorMessage = null;
      notifyListeners();
    } catch (e) {
      loading = false;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isSignedIn = false;
      notifyListeners();
    }
  }

  Future<void> registerWithEmail({
    required String name,
    required String university,
    required String universityId,
    required String email,
    required String password,
    String? phone,
    String? studentId,
  }) async {
    try {
      loading = true;
      errorMessage = null;
      notifyListeners();

      // Call Firebase registration
      final userModel = await _authService.registerWithEmail(
        name: name,
        university: university,
        universityId: universityId,
        email: email,
        password: password,
        phone: phone,
        studentId: studentId,
      );

      // Update local state
      user = userModel;
      _isSignedIn = true;
      loading = false;
      errorMessage = null;
      notifyListeners();
    } catch (e) {
      loading = false;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isSignedIn = false;
      notifyListeners();
      if (_debugAuthProvider) {}
    }
  }

  Future<void> signOut() async {
    _isSignedIn = false;
    user = UserModel(
      uid: '',
      name: '',
      university: '',
      universityId: '',
      email: '',
      phone: null,
      photoUrl: null,
      rating: 0.0,
      totalRatings: 0,
      studentId: null,
      isVerified: false,
      status: 'active',
      isAdmin: false,
      purchaseCount: 0,
      totalSpent: 0,
    );
    notifyListeners();
  }
}
