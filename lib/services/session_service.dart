import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const _rollNoKey = 'logged_in_roll_no';

  static Future<void> saveRollNo(String rollNo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_rollNoKey, rollNo);
  }

  static Future<String?> getSavedRollNo() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_rollNoKey);
  }

  static Future<void> clearRollNo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_rollNoKey);
  }
}
