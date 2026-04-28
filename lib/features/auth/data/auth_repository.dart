import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_init.dart';

/// Wrapper minimal sur `supabase.auth` qui expose des méthodes métier
/// (signIn, signUp, …) et laisse remonter les [AuthException] pour que
/// l'UI les affiche.
class AuthRepository {
  AuthRepository(this._client);
  final SupabaseClient _client;

  GoTrueClient get auth => _client.auth;

  Session? get currentSession => auth.currentSession;
  User? get currentUser => auth.currentUser;

  Stream<AuthState> authStateChanges() => auth.onAuthStateChange;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? fullName,
  }) {
    return auth.signUp(
      email: email,
      password: password,
      data: fullName != null && fullName.isNotEmpty
          ? {'full_name': fullName}
          : null,
    );
  }

  Future<void> sendPasswordReset(String email) {
    return auth.resetPasswordForEmail(email);
  }

  Future<AuthResponse> verifyRecoveryOtp({
    required String email,
    required String token,
  }) {
    return auth.verifyOTP(
      email: email,
      token: token,
      type: OtpType.recovery,
    );
  }

  Future<void> signOut() => auth.signOut();
}

final authRepository = AuthRepository(supabase);
