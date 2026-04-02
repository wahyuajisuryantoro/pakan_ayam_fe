import 'package:get_storage/get_storage.dart';
import 'package:pakan_ayam/app/models/User.dart';

class StorageService {
  final GetStorage _box = GetStorage();

  // Keys untuk penyimpanan
  static const String keyUser = 'user_data';
  static const String keyToken = 'auth_token';
  static const String keyEmail = 'user_email';
  static const String keyFcmToken =
      'fcm_token'; 

  // Menyimpan data user
  Future<void> saveUserData(User user) async {
    await _box.write(keyUser, user.toJson());
    await _box.write(keyEmail, user.email);
  }

  // Mendapatkan data user
  User? getUserData() {
    final userData = _box.read(keyUser);
    if (userData != null) {
      return User.fromJson(userData);
    }
    return null;
  }

  // Menyimpan token
  Future<void> saveToken(String token) async {
    await _box.write(keyToken, token);
  }

  // Mendapatkan token
  String? getToken() {
    return _box.read(keyToken);
  }

  // Menyimpan FCM token
  Future<void> saveFcmToken(String token) async {
    await _box.write(keyFcmToken, token);
  }

  // Mendapatkan FCM token
  String? getFcmToken() {
    return _box.read(keyFcmToken);
  }

  // Mendapatkan email
  String? getEmail() {
    return _box.read(keyEmail);
  }

  Future<void> clearStorage() async {
    final fcmToken = getFcmToken();
    await _box.erase();
    if (fcmToken != null) {
      await saveFcmToken(fcmToken);
    }
  }

  // Cek apakah user sudah login
  bool isLoggedIn() {
    return getToken() != null && getUserData() != null;
  }

  // Mendapatkan role user
  String? getUserRole() {
    final user = getUserData();
    return user?.isAdmin == true ? 'admin' : 'karyawan';
  }
}
