import 'package:task_manager/models/users.dart';

class UserSession {
  static User? currentUser;

  static bool get isLoggedIn {
    return currentUser != null;
  }

  static void logout() {
    currentUser = null;
  }
}
