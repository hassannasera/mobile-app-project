class UserSession {
  static Map<String, dynamic>? currentUser;

  static void login(Map<String, dynamic> user) {
    currentUser = user;
  }

  static void logout() {
    currentUser = null;
  }

  static bool get isLoggedIn => currentUser != null;
}
