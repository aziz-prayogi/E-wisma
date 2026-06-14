import 'dart:convert';
import 'package:http/http.dart' as http;
// Sesuaikan import ini dengan lokasi file di project lu
import '../config/api_config.dart';
import 'auth_service.dart';

class CouponService {
  // ==========================================
  // READ: Ambil Semua Kupon
  // ==========================================
  static Future<List<dynamic>> getCoupons() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/coupons');
    String? token = await AuthService.getToken();

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return jsonResponse['data'] ?? [];
      } else {
        print('Gagal load kupon. Status Code: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error getCoupons: $e');
      return [];
    }
  }


  static Future<bool> createCoupon({
    required String code,
    required String discountType, // 'fixed' atau 'percentage'
    required int discountValue,
    required String expiryDate,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/coupons');
    String? token = await AuthService.getToken();

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'code': code.toUpperCase(), // Pastikan kupon selalu huruf besar
          'discount_type': discountType,
          'discount_value': discountValue,
          'expiry_date': expiryDate,
          'is_active': true, // Otomatis aktif saat dibuat
        }),
      );
      
      if (response.statusCode != 200 && response.statusCode != 201) {
        print('Gagal buat kupon: ${response.body}');
      }
      
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Error createCoupon: $e');
      return false;
    }
  }

  // ==========================================
  // DELETE: Hapus Kupon
  // ==========================================
  static Future<bool> deleteCoupon(int id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/coupons/$id');
    String? token = await AuthService.getToken();

    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      
      if (response.statusCode != 200) {
        print('Gagal hapus kupon: ${response.body}');
      }
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleteCoupon: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>> validateCoupon(String code) async {
    // Sesuaikan dengan route Golang lu (kalau lu pakai /api/check-coupon)
    // Asumsinya ApiConfig.baseUrl lu udah ada '/api'-nya
    final url = Uri.parse('${ApiConfig.baseUrl}/check-coupon'); 
    String? token = await AuthService.getToken(); // Ambil token user yang lagi login

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', 
        },
        // Kirim json formatnya sesuai struct Golang lu (huruf kecil)
        body: jsonEncode({'code': code}), 
      );

      final jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': jsonResponse['message'],
          'data': jsonResponse['data'],
        };
      } else {
        return {
          'success': false,
          'message': jsonResponse['error'] ?? 'Gagal memvalidasi kupon',
        };
      }
    } catch (e) {
      print('Error validateCoupon: $e');
      return {'success': false, 'message': 'Terjadi kesalahan jaringan'};
    }
  }
}