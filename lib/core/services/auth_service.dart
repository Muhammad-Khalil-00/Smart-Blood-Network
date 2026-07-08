import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

/// Handles all authentication flows: sign up, login, logout,
/// password reset, and session/profile bootstrapping.
class AuthService {
  final SupabaseClient _client = SupabaseService.client;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Signs up a new user. The corresponding `profiles` row is created
  /// automatically by a database trigger (see
  /// supabase/migrations/001_initial_schema.sql -> handle_new_user()) —
  /// we deliberately do NOT insert it again here. Doing so from the
  /// client can race with the trigger and/or run before the session's
  /// JWT is attached, which trips the "auth.uid() = id" RLS policy
  /// with a 42501 error.
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    required String role, // donor | patient | hospital
  }) {
    return _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName, 'role': role},
    );
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() => _client.auth.signOut();

  Future<void> sendPasswordResetEmail(String email) {
    return _client.auth.resetPasswordForEmail(email);
  }

  Future<UserResponse> updatePassword(String newPassword) {
    return _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  User? get currentUser => _client.auth.currentUser;
  bool get isLoggedIn => currentUser != null;
}