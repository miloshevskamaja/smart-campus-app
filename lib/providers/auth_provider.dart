import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthStatus _status = AuthStatus.unknown;
  UserModel? _user;
  String? _errorMessage;
  bool _isLoading = false;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  AuthProvider() {
    debugPrint('▶ [AuthProvider] constructor — listening to authStateChanges');
    _authService.authStateChanges.listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    debugPrint('▶ [AuthProvider] _onAuthStateChanged — firebaseUser: ${firebaseUser?.uid ?? 'null'}');
    if (firebaseUser == null) {
      _status = AuthStatus.unauthenticated;
      _user = null;
      debugPrint('✓ [AuthProvider] status → unauthenticated');
    } else {
      try {
        debugPrint('▶ [AuthProvider] fetchCurrentUser() for uid=${firebaseUser.uid}');
        _user = await _authService.fetchCurrentUser();
        _status = _user != null
            ? AuthStatus.authenticated
            : AuthStatus.unauthenticated;
        debugPrint('✓ [AuthProvider] status → $_status, user=${_user?.fullName}');
      } catch (e) {
        debugPrint('✗ [AuthProvider] fetchCurrentUser failed: $e');
        _status = AuthStatus.unauthenticated;
        _user = null;
      }
    }
    notifyListeners();
    debugPrint('✓ [AuthProvider] notifyListeners() called — status=$_status');
  }

  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    required String studentId,
    required String program,
    required int year,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _user = await _authService.register(
        email: email,
        password: password,
        fullName: fullName,
        studentId: studentId,
        program: program,
        year: year,
      );
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapFirebaseError(e.code);
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Настана грешка при регистрација. Обиди се повторно.';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _user = await _authService.signIn(email: email, password: password);
      if (_user == null) {
        _errorMessage = 'Профилот не е пронајден. Избриши го акаунтот и регистрирај се одново.';
        notifyListeners();
        return false;
      }
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapFirebaseError(e.code);
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Настана грешка. Обиди се повторно.';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> updateProfile(UserModel updated) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.updateProfile(updated);
      _user = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Грешка при зачувување на профилот.';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Stores image as base64 in Firestore — avoids Firebase Storage dependency.
  Future<bool> updateProfilePhoto(Uint8List imageBytes) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final base64Str = base64Encode(imageBytes);
      await _authService.updateProfilePhotoBase64(_user!.uid, base64Str);
      _user = _user!.copyWith(profileImageBase64: base64Str);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Грешка при зачувување на сликата.';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Корисникот не е пронајден.';
      case 'wrong-password':
        return 'Погрешна лозинка.';
      case 'email-already-in-use':
        return 'Email адресата е веќе во употреба.';
      case 'invalid-email':
        return 'Невалидна email адреса.';
      case 'weak-password':
        return 'Лозинката е премногу слаба (минимум 6 знаци).';
      case 'network-request-failed':
        return 'Грешка во мрежата. Провери го интернетот.';
      case 'too-many-requests':
        return 'Премногу обиди. Обиди се подоцна.';
      case 'invalid-credential':
        return 'Погрешен email или лозинка.';
      default:
        return 'Настана грешка. Обиди се повторно.';
    }
  }
}
