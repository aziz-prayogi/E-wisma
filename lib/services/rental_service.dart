import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/rental_model.dart';
import 'auth_service.dart';
import 'dart:io';


class RentalService {
  // Mengambil daftar sewa milik user yang sedang login
  static Future<List<RentalModel>> getMyRentals() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/my-rentals');
    
    // Ambil token dari memori HP
    String? token = await AuthService.getToken();

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // Sertakan tiket satpam
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> rentalsJson = data['data']; // Ambil array 'data' dari response Golang
        
        // Ubah JSON menjadi List of RentalModel
        return rentalsJson.map((json) => RentalModel.fromJson(json)).toList();
      } else {
        print('Gagal mengambil data rental: ${response.body}');
        return [];
      }
    } catch (e) {
      print('Error getMyRentals: $e');
      return [];
    }
  }
   
  static Future<bool> createRental({
    required int roomId,
    required int durationMonths,
    required int totalPrice,
    required File ktpImage, // Tambahan parameter file KTP
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/rentals');
    String? token = await AuthService.getToken();

    try {
      print('📸 Menyiapkan data sewa & KTP untuk dikirim...');
      
      // Menggunakan MultipartRequest karena ada pengiriman file
      var request = http.MultipartRequest('POST', url);
      request.headers['Authorization'] = 'Bearer $token';

      // 1. Masukkan data teks (harus diubah jadi String)
      request.fields['room_id'] = roomId.toString();
      request.fields['duration'] = durationMonths.toString(); // Sesuaikan dengan key c.PostForm di Golang
      request.fields['total_price'] = totalPrice.toString();

      // 2. Masukkan file gambar KTP
      // Nama field 'ktp_image' HARUS SAMA dengan c.FormFile("ktp_image") di Golang
      var multipartFile = await http.MultipartFile.fromPath(
        'ktp_image', 
        ktpImage.path,
      );
      request.files.add(multipartFile);

      // 3. Kirim ke server dengan batas waktu (timeout)
      print('🚀 Mengirim pengajuan sewa ke Golang...');
      var streamedResponse = await request.send().timeout(const Duration(seconds: 15));
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Pengajuan sewa berhasil!');
        return true;
      } else {
        print('❌ Gagal sewa: Error ${response.statusCode} | ${response.body}');
        return false;
      }
    } catch (e) {
      print('🚨 Error createRental: $e');
      return false;
    }
  }

  static Future<bool> uploadPaymentProof(int rentalId, int amount, File imageFile) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/payments');
    String? token = await AuthService.getToken();

    try {
      print('📸 Menyiapkan paket gambar untuk dikirim...');
      var request = http.MultipartRequest('POST', url);
      request.headers['Authorization'] = 'Bearer $token';

      request.fields['rental_id'] = rentalId.toString();
      request.fields['amount'] = amount.toString(); 

      var multipartFile = await http.MultipartFile.fromPath(
        'receipt', 
        imageFile.path,
      );
      request.files.add(multipartFile);

      print('🚀 Mulai mengirim ke Golang: $url');
      
      // TAMBAH TIMEOUT 10 DETIK DI SINI AGAR TIDAK LOADING SELAMANYA
      var streamedResponse = await request.send().timeout(const Duration(seconds: 10));
      
      print('✅ Paket sampai di Golang! Membaca respons...');
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        print('❌ Gagal dari Golang: Error ${response.statusCode} | ${response.body}');
        return false;
      }
    } catch (e) {
      // JIKA NYANGKUT LEBIH DARI 10 DETIK, ERRORNYA AKAN TERTANGKAP DI SINI
      print('🚨 Error uploadPaymentProof: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>> getAdminReports() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/rentals');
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
        return {
          'success': true,
          'rentals': jsonResponse['data'] ?? [],
          'total_revenue': jsonResponse['total_revenue'] ?? 0,
        };
      }
      return {'success': false, 'rentals': [], 'total_revenue': 0};
    } catch (e) {
      print('Error getAdminReports: $e');
      return {'success': false, 'rentals': [], 'total_revenue': 0};
    }
  }
}