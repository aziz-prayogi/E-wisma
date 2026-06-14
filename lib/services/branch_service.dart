import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/branch_model.dart';
import 'auth_service.dart';

class BranchService {
  // Mengambil daftar cabang kontrakan dari server
  static Future<List<BranchModel>> getBranches() async {
    final url = Uri.parse('${ApiConfig.baseUrl}/branches');
    
    // Ambil tiket satpam (token)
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
        final data = jsonDecode(response.body);
        List<dynamic> branchesJson = data['data']; 
        
        return branchesJson.map((json) => BranchModel.fromJson(json)).toList();
      } else {
        print('Gagal mengambil data cabang: ${response.body}');
        return [];
      }
    } catch (e) {
      print('Error getBranches: $e');
      return [];
    }
  }

  static Future<bool> createBranch({
    required String name,
    required String address,
    required String description,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/branches'); 
    String? token = await AuthService.getToken();

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'name': name,
          'address': address,
          'description': description,
        }),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Error createBranch: $e');
      return false;
    }
  }

  static Future<bool> updateBranch({
    required int id,
    required String name,
    required String address,
    required String description,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/branches/$id'); 
    String? token = await AuthService.getToken();

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'name': name,
          'address': address,
          'description': description,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error updateBranch: $e');
      return false;
    }
  }

  static Future<bool> deleteBranch(int id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/branches/$id'); 
    String? token = await AuthService.getToken();

    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      
      // CCTV kecil-kecilan buat ngecek kalau ada error
      if (response.statusCode != 200) {
        print('Error dari server pas delete: ${response.body}');
      }
      
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleteBranch: $e');
      return false;
    }
  }
}