import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/app_constants.dart'; // Import Constants

class ChatRepository {
  Future<String> sendMessage(String message) async {
    try {
      final response = await http.post(
        // Panggil URL dari AppConstants
        Uri.parse(AppConstants.chatbotUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"question": message}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Mengambil value dari key "answer"
        return data['answer'] ?? "Maaf, saya tidak mengerti.";
      } else {
        throw "Gagal terhubung ke AI (${response.statusCode})";
      }
    } catch (e) {
      throw "Terjadi kesalahan: $e";
    }
  }
}