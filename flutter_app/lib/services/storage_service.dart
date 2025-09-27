import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import '../models/user.dart';
import '../utils/constants.dart';

class StorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(), // ✅ Fixed here
  );

  // Token management
  static Future<void> saveToken(String token) async {
    await _storage.write(key: AppConstants.tokenKey, value: token);
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: AppConstants.tokenKey);
  }

  static Future<void> removeToken() async {
    await _storage.delete(key: AppConstants.tokenKey);
  }

  // User data management
  static Future<void> saveUser(User user) async {
    final userJson = jsonEncode(user.toJson());
    await _storage.write(key: AppConstants.userKey, value: userJson);
    await _storage.write(key: AppConstants.roleKey, value: user.role.toString());
  }

  static Future<User?> getUser() async {
    final userJson = await _storage.read(key: AppConstants.userKey);
    if (userJson != null) {
      final userMap = jsonDecode(userJson) as Map<String, dynamic>;
      return User.fromJson(userMap);
    }
    return null;
  }

  static Future<UserRole?> getUserRole() async {
    final roleString = await _storage.read(key: AppConstants.roleKey);
    if (roleString != null) {
      return UserRole.values.firstWhere(
            (e) => e.toString() == roleString,
        orElse: () => UserRole.student,
      );
    }
    return null;
  }

  static Future<void> removeUser() async {
    await _storage.delete(key: AppConstants.userKey);
    await _storage.delete(key: AppConstants.roleKey);
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    final user = await getUser();
    return token != null && user != null;
  }

  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}