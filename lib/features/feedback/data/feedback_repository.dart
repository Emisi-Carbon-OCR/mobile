import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/app_constants.dart';
import '../../../core/services/session_service.dart';

class FeedbackRepository {

  // 1. Cek Sentimen ke AI (Sekarang mengembalikan Map berisi label & confidence)
  Future<Map<String, dynamic>> analyzeSentiment(String text) async {
    try {
      final response = await http.post(
        Uri.parse(AppConstants.sentimentUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"text": text}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Format response AI:
        // { "sentiment": { "label": "netral", "confidence": 0.509, ... } }
        final sentimentData = data['sentiment'];

        return {
          "label": sentimentData['label'] ?? "netral",
          "confidence": (sentimentData['confidence'] ?? 0.0).toDouble(),
        };
      }
      return {"label": "netral", "confidence": 0.0};
    } catch (e) {
      return {"label": "netral", "confidence": 0.0};
    }
  }

  // 2. Kirim Feedback ke Backend (SESUAIKAN KEY DENGAN BACKEND)
  Future<void> submitFeedback({
    required String comment,
    required String sentiment,
    required double confidence,
  }) async {
    final token = await SessionService.getToken();

    final response = await http.post(
      Uri.parse(AppConstants.reviewEndpoint),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      // 👇 PERBAIKAN DISINI: Sesuaikan key dengan src/routes/review.ts
      body: jsonEncode({
        'review_text': comment, // Backend minta 'review_text', bukan 'comment'
        'sentiment': sentiment,
        'confidence': confidence, // Backend mewajibkan ini (number)
        // 'rating': rating // HAPUS INI karena tidak ada kolom rating di schema.prisma
      }),
    );

    if (response.statusCode >= 300) {
      // Baca pesan error dari backend jika ada
      final respBody = jsonDecode(response.body);
      throw respBody['message'] ?? "Gagal mengirim ulasan.";
    }
  }
}