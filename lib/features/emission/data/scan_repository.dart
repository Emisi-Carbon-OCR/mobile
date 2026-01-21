import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // Pastikan import ini ada
import '../../../core/constants/app_constants.dart';
import '../../../core/services/session_service.dart';

// ================= MODELS =================

class ScanItem {
  String produk;
  String quantity;
  String unit; // 'kg', 'gram', 'liter', 'ml', 'pcs'
  ScanItem({required this.produk, this.quantity = "", this.unit = "kg"});
}

class AiDetailItem {
  final String produk;
  final double emisi;
  final String kategori;
  AiDetailItem({required this.produk, required this.emisi, required this.kategori});

  factory AiDetailItem.fromJson(Map<String, dynamic> json) => AiDetailItem(
    produk: json['produk']?.toString() ?? '',
    emisi: (json['emisi'] ?? 0).toDouble(),
    kategori: json['kategori']?.toString() ?? 'Lainnya',
  );

  Map<String, dynamic> toJson() => {'produk': produk, 'emisi': emisi, 'kategori': kategori};
}

class AiCalculationResult {
  final double totalKarbon;
  final List<AiDetailItem> details;
  AiCalculationResult({required this.totalKarbon, required this.details});

  factory AiCalculationResult.fromJson(Map<String, dynamic> json) {
    return AiCalculationResult(
      totalKarbon: (json['total_karbon'] ?? 0).toDouble(),
      details: (json['detail'] as List? ?? []).map((e) => AiDetailItem.fromJson(e)).toList(),
    );
  }
}

// ================= REPOSITORY =================

class ScanRepository {

  // 1. Upload & Predict (AI)
  Future<List<String>> predictImage(File imageFile) async {
    final url = Uri.parse('${AppConstants.aiBaseUrl}/predict-carbon');
    final request = http.MultipartRequest('POST', url);

    // 🔥 FIX 1: Deteksi ekstensi file agar header Content-Type benar (jpeg vs png)
    String extension = imageFile.path.split('.').last.toLowerCase();
    String subtype = (extension == 'png') ? 'png' : 'jpeg';

    request.files.add(await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
        contentType: MediaType('image', subtype),
        filename: 'upload.$subtype' // Nama file disesuaikan
    ));

    try {
      final streamedRes = await request.send();
      final res = await http.Response.fromStream(streamedRes);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return (data['detected_products'] as List).map((e) {
          if (e is Map) {
            return e['produk']?.toString() ?? "Produk Tak Dikenal";
          }
          return e.toString();
        }).toList();
      }
      throw "Gagal memproses gambar (AI Error ${res.statusCode}). Pastikan foto jelas.";
    } catch (e) {
      throw "Gagal koneksi ke AI: $e";
    }
  }

  // 2. Hitung Emisi (AI)
  Future<AiCalculationResult> calculateCarbon(List<Map<String, dynamic>> items) async {
    final res = await http.post(
      Uri.parse('${AppConstants.aiBaseUrl}/calculate-carbon'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'items': items}),
    );

    if (res.statusCode == 200) {
      return AiCalculationResult.fromJson(jsonDecode(res.body));
    }
    throw "Gagal menghitung emisi.";
  }

  // 3. Simpan ke Database (Backend Utama)
  Future<void> submitEmission(double total, List<AiDetailItem> items) async {
    // 🔥 FIX 2: Ambil Token Langsung dari Supabase Client (Agar Token Fresh untuk OAuth)
    final session = Supabase.instance.client.auth.currentSession;
    String? token = session?.accessToken;

    // Jika expired, coba refresh
    if (session?.isExpired ?? false) {
      try {
        final refresh = await Supabase.instance.client.auth.refreshSession();
        token = refresh.session?.accessToken;
      } catch (_) {}
    }

    // Fallback ke local storage jika supabase client null
    if (token == null) {
      token = await SessionService.getToken();
    }

    if (token == null) throw "Sesi kadaluarsa. Silakan login ulang.";

    final res = await http.post(
      Uri.parse('${AppConstants.apiBaseUrl}/emission'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token'
      },
      body: jsonEncode({
        'total_karbon': total,
        'detail': items.map((e) => e.toJson()).toList()
      }),
    );

    if (res.statusCode >= 300) {
      try {
        final errBody = jsonDecode(res.body);
        throw errBody['message'] ?? "Gagal menyimpan riwayat (Error ${res.statusCode})";
      } catch (_) {
        throw "Gagal menyimpan riwayat (Error ${res.statusCode})";
      }
    }
  }
}