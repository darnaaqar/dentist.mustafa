import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../domain/clinic_models.dart';
import 'clinic_repository.dart';

class AuthController extends ChangeNotifier {
  AuthController({
    required this.demoMode,
    required ClinicRepository clinicRepository,
  }) : _clinicRepository = clinicRepository {
    if (!demoMode) {
      _authSubscription = FirebaseAuth.instance.authStateChanges().listen(
        _handleFirebaseUser,
      );
    }
  }

  final bool demoMode;
  final ClinicRepository _clinicRepository;
  StreamSubscription<User?>? _authSubscription;
  User? _firebaseUser;
  ClinicUser? _demoUser;
  bool _isAdmin = false;
  bool _disposed = false;
  int _authRevision = 0;

  bool get isSignedIn => demoMode ? _demoUser != null : _firebaseUser != null;

  bool get isAdmin => demoMode ? _demoUser?.isAdmin ?? false : _isAdmin;

  ClinicUser? get currentUser {
    if (demoMode) return _demoUser;
    final user = _firebaseUser;
    if (user == null) return null;
    return ClinicUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      isAdmin: _isAdmin,
    );
  }

  Future<void> _handleFirebaseUser(User? user) async {
    final revision = ++_authRevision;
    _firebaseUser = user;
    _isAdmin = false;
    if (!_disposed) notifyListeners();
    if (user != null) {
      try {
        final isAdmin = await _clinicRepository.isClinicAdmin(user.uid);
        if (_disposed || revision != _authRevision) return;
        _isAdmin = isAdmin;
      } catch (error) {
        debugPrint('Unable to load clinic access: $error');
      }
    }
    if (!_disposed && revision == _authRevision) notifyListeners();
  }

  Future<void> signIn({required String email, required String password}) async {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> sendPasswordReset(String email) async {
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> createPatientAccount({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final credential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
    await credential.user?.updateDisplayName(displayName.trim());
    await _clinicRepository.createUserProfile(
      uid: credential.user!.uid,
      email: email.trim(),
      displayName: displayName.trim(),
    );
  }

  void enterDemoPatient() {
    if (!demoMode) return;
    _demoUser = const ClinicUser(
      uid: 'local-patient',
      email: 'patient@local.invalid',
      isDemo: true,
    );
    notifyListeners();
  }

  void enterDemoDoctor() {
    if (!demoMode) return;
    _demoUser = const ClinicUser(
      uid: 'local-clinic-team',
      email: 'clinic-team@local.invalid',
      isAdmin: true,
      isDemo: true,
    );
    notifyListeners();
  }

  Future<void> signOut() async {
    if (demoMode) {
      _demoUser = null;
      notifyListeners();
      return;
    }
    await FirebaseAuth.instance.signOut();
  }

  Future<void> deleteAccount({required String password}) async {
    if (demoMode) {
      _demoUser = null;
      notifyListeners();
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) return;

    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: password,
    );
    await user.reauthenticateWithCredential(credential);
    await _clinicRepository.deleteUserData(user.uid);
    await user.delete();
  }

  @override
  void dispose() {
    _disposed = true;
    _authSubscription?.cancel();
    super.dispose();
  }
}
