import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class AdminService {
  // 1. Ambil daftar pembayaran yang menunggu verifikasi
  static Future<List<dynamic>> getPendingPayments() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/payments/pending');
    String? token = await AuthService.getToken();
    
    // CCTV 1: Cek apakah fungsi ini dipanggil
    

    try {
      final response = await http.get(url, headers: {'Authorization': 'Bearer $token'});
      


      if (response.statusCode == 200) {
        return jsonDecode(response.body)['data'] ?? [];
      }
    } catch (e) {

      print('🚨 Error getPendingPayments: $e');
    }
    return [];
  }

  // 2. Ambil daftar pengajuan sewa (booking) yang baru masuk
  static Future<List<dynamic>> getPendingRentals() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/rentals/pending');
    String? token = await AuthService.getToken();

    try {
      final response = await http.get(url, headers: {'Authorization': 'Bearer $token'});
      if (response.statusCode == 200) {
        return jsonDecode(response.body)['data'] ?? [];
      }
    } catch (e) {
      print('Error getPendingRentals: $e');
    }
    return [];
  }

  // 3. Verifikasi / Setujui Pembayaran
  static Future<bool> verifyPayment(int paymentId, String status) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/payments/$paymentId/verify');
    String? token = await AuthService.getToken();

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        // Sesuai dengan backend Golang, kita kirim status 'verified' atau 'rejected'
        body: jsonEncode({'status': status}), 
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error verifyPayment: $e');
      return false;
    }
  }

  // 4. Verifikasi / Setujui KTP Pengajuan Sewa
  static Future<bool> verifyRental(int rentalId, String status) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/rentals/$rentalId/verify');
    String? token = await AuthService.getToken();

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        // Kirim status 'approved' atau 'rejected' ke Golang
        body: jsonEncode({'status': status}), 
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error verifyRental: $e');
      return false;
    }
  }

  
  
}