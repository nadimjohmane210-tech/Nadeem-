import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  Session? get currentSession => _client?.auth.currentSession;
  User? get currentUser => _client?.auth.currentUser;

  Stream<AuthState> authStateChanges() {
    final client = _client;
    if (client == null) return const Stream.empty();
    return client.auth.onAuthStateChange;
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) {
      throw StateError('Supabase غير مهيأ بعد. أضف مفاتيح البناء السحابي.');
    }
    return client.auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    required String username,
  }) async {
    final client = _client;
    if (client == null) {
      throw StateError('Supabase غير مهيأ بعد. أضف مفاتيح البناء السحابي.');
    }
    return client.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'username': username,
      },
    );
  }

  Future<void> signOut() async {
    await _client?.auth.signOut();
  }
}
