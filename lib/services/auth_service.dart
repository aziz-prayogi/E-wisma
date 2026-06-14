import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class AuthService {
  
  // Fungsi Login
  static Future<bool> login(String email, String password) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/login');

    try {
      // Mengirim request POST ke Golang
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      // Jika Golang merespons sukses (Status 200)
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token']; // Ambil token dari respons Golang

        // Simpan token ke brankas HP (SharedPreferences)
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', token);
        
        return true; // Login berhasil
      } else {
        // Jika email/password salah
        print('Login Gagal: ${response.body}');
        return false; 
      }
    } catch (e) {
      print('Error saat login: $e');
      return false;
    }
  }

  // Fungsi untuk mengambil token (akan dipakai saat mau request data cabang/kamar)
  static Future<String?> getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  // Fungsi Logout (Hapus token dari memori HP)
  static Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }

  static Future<bool> register(String name, String email, String password, String phone) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/register');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'phone': phone,
        }),
      );

      // Sesuai dengan API Golang kita, sukses create data me-return status 201 (Created)
      if (response.statusCode == 201) {
        return true; 
      } else {
        print('Register Gagal: ${response.body}');
        return false; 
      }
    } catch (e) {
      print('Error saat register: $e');
      return false;
    }
  }
}