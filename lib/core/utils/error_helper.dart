import 'package:supabase_flutter/supabase_flutter.dart';

/// Converts raw Supabase/Postgrest exceptions into short, friendly
/// messages that make sense to an end user (instead of showing
/// "PostgrestException(...)" or "AuthException(...)" verbatim).
String friendlyAuthError(Object error) {
  if (error is AuthException) {
    final msg = error.message.toLowerCase();
    if (msg.contains('invalid login credentials')) {
      return 'Incorrect email or password. Please try again.';
    }
    if (msg.contains('user already registered') || msg.contains('already registered')) {
      return 'This email is already registered. Try logging in instead.';
    }
    if (msg.contains('password should be at least')) {
      return 'Password must be at least 6 characters long.';
    }
    if (msg.contains('email not confirmed')) {
      return 'Please verify your email first (check your inbox), then log in.';
    }
    if (msg.contains('rate limit')) {
      return 'Too many attempts. Please wait a moment and try again.';
    }
    return error.message;
  }

  if (error is PostgrestException) {
    if (error.code == '42501') {
      return 'Permission error while saving your profile. Please restart the app and try logging in again.';
    }
    return 'Something went wrong (${error.message}). Please try again.';
  }

  return error.toString();
}