import 'package:flutter/foundation.dart';

/// Tiny in-memory auth state. Replace with a real backend (Firebase,
/// Supabase, your own API...) -- a great first contribution!
class AuthState {
  static final loggedIn = ValueNotifier<bool>(false);
  static String? email;
}
