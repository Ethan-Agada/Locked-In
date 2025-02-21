import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

final authServiceProvider = Provider((ref) => AuthService());

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;
  DateTime? _lastSignUpAttempt;
  static const int _cooldownSeconds = 60; // 1 minute cooldown

  Session? get currentSession => _supabase.auth.currentSession;

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    // Check cooldown period
    if (_lastSignUpAttempt != null) {
      final timeSinceLastAttempt = DateTime.now().difference(_lastSignUpAttempt!);
      if (timeSinceLastAttempt.inSeconds < _cooldownSeconds) {
        final remainingSeconds = _cooldownSeconds - timeSinceLastAttempt.inSeconds;
        throw 'Please wait ${remainingSeconds} seconds before trying again';
      }
    }

    try {
      _lastSignUpAttempt = DateTime.now();

      // First, sign up the user
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'name': name},  // This metadata will be available in auth.users
      );

      if (response.user == null) {
        throw 'Registration failed';
      }

      try {
        // Create their profile
        await _supabase.from('profiles').upsert({
          'id': response.user!.id,
          'name': name,
          'email': email,
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        });
      } catch (dbError) {
        print('Profile creation error: $dbError');
        // Instead of trying to delete the auth user (which requires admin rights),
        // we'll just throw an error so the user can try again
        throw 'Failed to create user profile. Please try again.';
      }

      // Sign out after profile creation (they'll need to verify email)
      await _supabase.auth.signOut();

    } catch (e) {
      print('Error during signup: $e'); // For debugging
      if (e is AuthException && e.statusCode == 429) {
        throw 'Too many attempts. Please wait ${_cooldownSeconds} seconds before trying again.';
      }
      throw _handleAuthError(e);
    }
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (response.user == null) {
        throw 'Login failed. Please check your credentials.';
      }
      
      return response;
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  User? get currentUser => _supabase.auth.currentUser;

  Stream<AuthState> authStateChanges() => _supabase.auth.onAuthStateChange;

  Future<void> resetPassword({required String email}) async {
    try {
      await _supabase.auth.resetPasswordForEmail(
        email,
      );
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw 'User not found';

      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      
      return response as Map<String, dynamic>;
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  String _handleAuthError(dynamic error) {
    print('Auth error details: $error'); // For debugging
    if (error is String) return error;
    if (error is AuthException) return error.message;
    return 'An error occurred';
  }
} 