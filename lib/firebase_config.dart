import 'package:firebase_core/firebase_core.dart';

// Values are loaded by --dart-define-from-file=firebase_config.json.
// The real configuration file is excluded from Git.
class FirebaseConfig {
  static const options = FirebaseOptions(
    apiKey: String.fromEnvironment('apiKey'),
    appId: String.fromEnvironment('appId'),
    messagingSenderId: String.fromEnvironment('messagingSenderId'),
    projectId: String.fromEnvironment('projectId'),
    authDomain: String.fromEnvironment('authDomain'),
    storageBucket: String.fromEnvironment('storageBucket'),
  );

  static bool get isConfigured => [
    options.apiKey,
    options.appId,
    options.messagingSenderId,
    options.projectId,
    options.authDomain ?? '',
  ].every((value) => value.isNotEmpty);
}
