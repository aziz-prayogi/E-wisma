import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/room_model.dart';
import 'auth_service.dart';

class RoomService {
  // Mengambil daftar kamar berdasarkan ID Cabang
  static Future<List<RoomModel>> getRoomsByBranch(int branchId) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/branches/$branchId/rooms');
    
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
        List<dynamic> roomsJson = data['data']; 
        
        return roomsJson.map((json) => RoomModel.fromJson(json)).toList();
      } else {
        print('Gagal mengambil data kamar: ${response.body}');
        return [];
      }
    } catch (e) {
      print('Error getRoomsByBranch: $e');
      return [];
    }
  }

  static Future<bool> createRoom({
    required int branchId,
    required String roomNumber,
    required int pricePerMonth,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/rooms'); 
    String? token = await AuthService.getToken();

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'branch_id': branchId,
          'room_number': roomNumber,
          'price_per_month': pricePerMonth,
        }),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        print('Error dari server: ${response.body}');
      }

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Error createRoom: $e');
      return false;
    }
  }
  
  static Future<bool> updateRoom({
    required int id,
    required String roomNumber,
    required int pricePerMonth,
    required String status,
  }) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/rooms/$id');
    String? token = await AuthService.getToken();

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'room_number': roomNumber,
          'price_per_month': pricePerMonth,
          'status': status,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error updateRoom: $e');
      return false;
    }
  }

  // DELETE: Hapus Kamar
  static Future<bool> deleteRoom(int id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/admin/rooms/$id');
    String? token = await AuthService.getToken();

    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error deleteRoom: $e');
      return false;
    }
  }
}
