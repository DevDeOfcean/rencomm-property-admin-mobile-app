import 'package:admin_mobile_app/utils/debug_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import '../models/user_model.dart';

class StorageHelper {
  static const _storage = FlutterSecureStorage();

  // Token storage
  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'token', value: token.trim());
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: 'token');
  }

  static Future<void> deleteToken() async {
    await _storage.delete(key: 'token');
  }

  // Refresh Token storage
  static Future<void> saveRefreshToken(String token) async {
    consoleLog('refresh token being saved $token');
    await _storage.write(key: 'refreshToken', value: token.trim());
  }

  static Future<String?> getRefreshToken() async {
    consoleLog('refresh token being get ');

    return await _storage.read(key: 'refreshToken');
  }

  static Future<void> deleteRefreshToken() async {
    consoleLog('refresh token being deleted ');
    await _storage.delete(key: 'refreshToken');
  }

  // User storage
  static Future<void> saveUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(user.toJson()));
  }

  static Future<UserModel?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    if (userJson != null) {
      return UserModel.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  static Future<void> deleteUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
  }

  static Future<void> savePendingSetupToken(String token) async {
    await _storage.write(key: 'pendingSetupToken', value: token.trim());
  }

  static Future<String?> getPendingSetupToken() async {
    return _storage.read(key: 'pendingSetupToken');
  }

  static Future<void> deletePendingSetupToken() async {
    await _storage.delete(key: 'pendingSetupToken');
  }

  static Future<void> savePendingProfile(Map<String, dynamic> profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pendingProfile', jsonEncode(profile));
  }

  static Future<Map<String, dynamic>?> getPendingProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final profile = prefs.getString('pendingProfile');
    if (profile == null) return null;
    final decoded = jsonDecode(profile);
    return decoded is Map<String, dynamic> ? decoded : null;
  }

  static Future<void> deletePendingProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('pendingProfile');
  }

  static Future<void> clearPendingRegistration() async {
    await deletePendingSetupToken();
    await deletePendingProfile();
  }

  // Clear all data
  static Future<void> clearAll() async {
    await deleteToken();
    await deleteRefreshToken();
    await deleteUser();
    await clearPendingRegistration();
  }
}
