
import 'package:flutter/foundation.dart' show kIsWeb; 

class ApiConfig {
  static const String serverIp = '10.178.174.103';
  // Mengatur Base URL secara otomatis tergantung platform yang dipakai
  static String get baseUrl {
    if (kIsWeb) {
      // Jika berjalan di Web (Chrome/Edge)
      return 'http://127.0.0.1:8080/api';
    } else {
      // Jika di Android Emulator (Non-Web)
      return 'http://10.0.2.2:8080/api'; 
      // return 'http://serverIp:8080/api'; 
    } 
  }


  static String get imageUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8080';
    } else {
      return 'http://10.0.2.2:8080';
    } 
  }
}