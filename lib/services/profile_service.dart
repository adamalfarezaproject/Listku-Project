import 'package:shared_preferences/shared_preferences.dart';

class ProfileService {
  static Future<Map<String, dynamic>> getProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString('name'),
      'email': prefs.getString('email'),
      'avatar': prefs.getString('avatar'),
      'notif': prefs.getBool('notif') ?? true,
    };
  }

  static Future<void> saveProfile(
    String name,
    String email, {
    String? avatar,
    bool? notif,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('name', name);
    await prefs.setString('email', email);

    if (avatar != null && avatar.isNotEmpty) {
      await prefs.setString('avatar', avatar);
    }

    if (notif != null) {
      await prefs.setBool('notif', notif);
    }
  }
}
