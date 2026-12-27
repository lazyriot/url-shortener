import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  static const String BaseUrl = "https://url-shortener-api-iyf9.onrender.com";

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
    ).timeout(const Duration(seconds: 60));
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



  static Future<Map<String, dynamic>> createurl(String originalUrl) async{
    final token = await const FlutterSecureStorage().read(key: "access_token");
    final url = Uri.parse("$BaseUrl/urls/");
    final response = await http.post(url, headers: {"Content-Type": "application/json", "Authorization": "Bearer $token"},
     body: json.encode({"original_url" :originalUrl}));
    final data = json.decode(response.body);
    if (response.statusCode ==200 || response.statusCode == 201){
      return {"success": true,
      "message": "URL shortened successfully",
      "data": data,};
    } else{
      return { "success" : false, "message": data["detail"]?? "Failed to shorten url", "statusCode": response.statusCode};
    }
  }


  static Future<Map<String, dynamic>> geturl() async{
    final token = await FlutterSecureStorage().read(key: "access_token");
    final url = Uri.parse("$BaseUrl/urls/");
    final response = await http.get(url, headers: {"Authorization": "Bearer $token"});
    final data = json.decode(response.body);
    if (response.statusCode ==200) {
      return {"success": true,
      "data": data,};
    } return {
    "success": false,
    "message": data["detail"] ?? "Failed to fetch URLs",
  };
  }



  static Future<Map<String, dynamic>> deleteUrl(int urlId) async{
    final token = await FlutterSecureStorage().read(key: "access_token");
    final url = Uri.parse("$BaseUrl/urls/$urlId");
    final response = await http.delete(url, headers: {"Authorization": "Bearer $token"}).timeout(const Duration(seconds: 60));
    
    if (response.statusCode ==200) {
      return {"success": true,
      "message": "url deleted successfully",};
    } 
    final data = json.decode(response.body);
    return {
    "success": false,
    "message": data["detail"] ?? "Failed to delete URLs",
  };
    
  }



  static Future<bool> checkAuth() async {
  final token = await const FlutterSecureStorage().read(
    key: "access_token",
  );

  if (token == null) return false;

  final result = await geturl();

  if (result["success"]) {
    return true;
  }

  if (result["statusCode"] == 401 ||
      result["statusCode"] == 403) {
    await const FlutterSecureStorage().delete(
      key: "access_token",
    );
    return false;
  }

  throw Exception(result["message"] ?? "Unable to verify authentication");
}



static Future<void> logout() async {
  await const FlutterSecureStorage().delete(
    key: "access_token",
  );
}
}
