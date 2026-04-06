import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  static final box = Hive.box('appBox');

  // ================= USERS =================

  static void saveUsers(List<String> users) {
    box.put("users", users);
  }

  static List<String> getUsers() {
    return List<String>.from(box.get("users", defaultValue: []));
  }

  // ================= PRESCRIPTIONS =================

  static void saveUserPrescriptions(
      String userName, List prescriptions) {
    box.put("prescriptions_$userName", prescriptions);
  }

  static List getUserPrescriptions(String userName) {
    return box.get("prescriptions_$userName", defaultValue: []);
  }
}