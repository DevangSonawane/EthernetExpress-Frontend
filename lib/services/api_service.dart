import 'package:dio/dio.dart';
import '../utils/token_storage.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(baseUrl: "https://api.itechseed.com"));

  /// -------------------
  /// Login API
  /// -------------------
  Future<bool> login(String email, String password) async {
    // 🚀 Mock login for testing (no API call yet)
    if (email == "test@itechseed.com" && password == "123456") {
      String token = "fake_jwt_token_123"; // sample fake token
      await TokenStorage.saveToken(token);

      // Save current login time
      await TokenStorage.saveLoginTime(DateTime.now().toIso8601String());

      return true;
    } else {
      return false; // invalid credentials
    }
  }

  /// -------------------
  /// Fetch profile (requires token)
  /// -------------------
  Future<Map<String, dynamic>?> getProfile() async {
    try {
      String? token = await TokenStorage.getToken();
      _dio.options.headers["Authorization"] = "Bearer $token";

      // Simulate API call
      await Future.delayed(Duration(seconds: 1));

      // Get actual login time from storage
      String? loginTime = await TokenStorage.getLoginTime();

      // Mock profile response
      return {
        "name": "John Doe",
        "employeeId": "EMP123",
        "lastLogin": loginTime ?? DateTime.now().toIso8601String(),
        "status": "Active",
      };
    } catch (e) {
      print("Error fetching profile: $e");
      return null;
    }
  }

  /// -------------------
  /// Fetch app info
  /// -------------------
  Future<Map<String, dynamic>> getAppInfo() async {
    // Simulate API call
    await Future.delayed(Duration(milliseconds: 500));
    return {
      "version": "1.0.0",
      "lastUpdated": "2025-10-09",
      "platform": "Android/iOS",
    };
  }

  /// -------------------
  /// Change password API
  /// -------------------
  Future<bool> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    // 🚀 Mock: accept only if currentPassword is '123456'
    await Future.delayed(Duration(seconds: 1)); // simulate network delay
    if (currentPassword == "123456") {
      return true; // success
    } else {
      return false; // fail
    }
  }
}
