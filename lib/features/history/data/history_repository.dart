import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/app_constants.dart';
import '../../../core/services/session_service.dart';
import 'history_model.dart';

class HistoryRepository {
  // Ambil List Riwayat
  Future<List<HistoryItem>> getList() async {
    final token = await SessionService.getToken();
    final res = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}/emission/history'), // Endpoint Web
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode == 200) {
      return (jsonDecode(res.body) as List)
          .map((e) => HistoryItem.fromJson(e))
          .toList();
    }
    throw "Gagal memuat riwayat";
  }

  // Ambil Detail Riwayat
  Future<HistoryItem> getDetail(String id) async {
    final token = await SessionService.getToken();
    final res = await http.get(
      Uri.parse('${AppConstants.apiBaseUrl}/emission/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode == 200) {
      return HistoryItem.fromJson(jsonDecode(res.body));
    }
    throw "Gagal memuat detail";
  }
}