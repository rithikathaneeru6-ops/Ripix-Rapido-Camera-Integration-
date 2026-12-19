// ─────────────────────────────────────────────────────────────────
// FakeAuthService — no Firebase, pure in-memory auth
// ─────────────────────────────────────────────────────────────────
class FakeAuthService {
  static String? _currentEmail;

  /// Returns true if login succeeds. Only accepts password123.
  static Future<bool> signIn(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 800)); // fake network
    if (password == 'password123' && email.trim().isNotEmpty) {
      _currentEmail = email.trim();
      return true;
    }
    return false;
  }

  static void signOut() {
    _currentEmail = null;
  }

  static String? get currentEmail => _currentEmail;
  static bool get isSignedIn => _currentEmail != null;
}
