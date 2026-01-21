import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/app_constants.dart';
import '../../../core/services/session_service.dart';

class ProfileRepository {
  Future<Map<String, dynamic>> getProfile() async {
    final token = await SessionService.getToken();
    final url = Uri.parse('${AppConstants.apiBaseUrl}/profile');

    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        // Fallback: Jika API gagal, ambil data dari sesi login lokal
        final localUser = await SessionService.getUser();
        if (localUser != null) return localUser;
        throw "Gagal memuat profil";
      }
    } catch (e) {
      // Fallback: Jika offline/error
      final localUser = await SessionService.getUser();
      if (localUser != null) return localUser;
      rethrow;
    }
  }
}