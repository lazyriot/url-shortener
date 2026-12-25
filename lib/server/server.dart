import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  static const String BaseUrl = "http://192.168.1.5:8000";

  static Future<Map<String, dynamic>> signup(
    String username,
    String email,
    String password,
  ) async {
    final url = Uri.parse("$BaseUrl/auth/signup");
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": username,
        "email": email,
        "password": password,
      }),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return {
        "success": true,
        "message": "Account created successfully",
        "data": data,
      };
    } else {
      return {
        "success": false,
        "message": data["detail"] ?? "something went wrong",
      };
    }
  }

  static Future<Map<String, dynamic>> signin(
    String username,
    String password,
  ) async {
    final url = Uri.parse("$BaseUrl/auth/signin");
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": username, "password": password}),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      final token = data["access_token"];
      await const FlutterSecureStorage().write(
        key: "access_token",
        value: token,
      );
      return {"success": true, "message": "Login successful"};
    } else {
      return {"success": false, "message": data["detail"] ?? "Login failed"};
    }
  }
}
