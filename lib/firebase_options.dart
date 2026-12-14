import 'package:firebase_core/firebase_core.dart';

abstract final class FirebaseBuildOptions {
  static const String _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const String _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const String _messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const String _projectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
  );

  static FirebaseOptions get android {
    final values = [_apiKey, _appId, _messagingSenderId, _projectId];
    if (values.any((value) => value.isEmpty)) {
      throw StateError(
        'Firebase options are missing. Use Demo mode, or pass the Firebase '
        'dart-defines described in README.md.',
      );
    }
    return const FirebaseOptions(
      apiKey: _apiKey,
      appId: _appId,
      messagingSenderId: _messagingSenderId,
      projectId: _projectId,
    );
  }
}
