import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/app_constants.dart';
import '../../../core/services/session_service.dart';
import 'dashboard_model.dart';

class DashboardRepository {
  Future<DashboardData> getDashboardData() async {
    final token = await SessionService.getToken();
    if (token == null) throw "Unauthorized";

    final response = await http.get(Uri.parse('${AppConstants.apiBaseUrl}/dashboard'), headers: {'Authorization': 'Bearer $token'});
    if (response.statusCode == 200) {
      return DashboardData.fromJson(jsonDecode(response.body));
    } else {
      throw "Gagal memuat dashboard";
    }
  }
}