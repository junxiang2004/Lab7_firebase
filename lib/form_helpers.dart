import 'package:firebase_core/firebase_core.dart';

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Email is required';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Enter a valid email address';
  }
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'Password is required';
  if (value.length < 6) return 'Use at least 6 characters';
  return null;
}

String firebaseMessage(FirebaseException error) => switch (error.code) {
  'email-already-in-use' => 'An account already exists with this email.',
  'invalid-email' => 'Enter a valid email address.',
  'weak-password' => 'Choose a stronger password with at least 6 characters.',
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' => 'The email or password is incorrect.',
  'user-disabled' => 'This account has been disabled.',
  'operation-not-allowed' =>
    'Enable Email/Password in Firebase Authentication.',
  'too-many-requests' => 'Too many attempts. Please try again later.',
  'network-request-failed' ||
  'unavailable' => 'Check your internet connection and try again.',
  'permission-denied' => 'Access denied. Check your login and Firestore rules.',
  _ => 'The request could not be completed. Please try again.',
};
