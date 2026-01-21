import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/session_service.dart';

class AuthRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ==========================================
  // LOGIN EMAIL BIASA
  // ==========================================
  Future<void> login(String email, String password) async {
    final url = Uri.parse('${AppConstants.authBaseUrl}/login');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        await SessionService.saveSession(data['access_token'], data['user']);
      } else {
        throw data['message'] ?? "Login gagal";
      }
    } catch (e) {
      rethrow;
    }
  }

  // ==========================================
  // REGISTER EMAIL BIASA
  // ==========================================
  Future<void> register(String email, String password, String name) async {
    final url = Uri.parse('${AppConstants.authBaseUrl}/register');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password, 'name': name}),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final data = jsonDecode(response.body);
        throw data['message'] ?? "Registrasi gagal";
      }
    } catch (e) {
      rethrow;
    }
  }

  // ==========================================
  // LOGIN GOOGLE NATIVE (POPUP HP)
  // ==========================================
  Future<void> loginWithGoogleNative() async {
    try {
      // Pastikan Client ID ini tipe WEB APPLICATION dari Google Cloud Console
      const webClientId = '1040870160604-2tfb2p09ghjudtj3a120g2j3h1b3ch70.apps.googleusercontent.com';

      final GoogleSignIn googleSignIn = GoogleSignIn(
        serverClientId: webClientId,
      );

      // 1. Force Logout Google di HP (Agar bisa pilih akun lagi)
      await googleSignIn.signOut();

      // 2. Tampilkan Popup Login
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) throw "Login dibatalkan";

      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      if (idToken == null) throw "Gagal mendapatkan ID Token dari Google";

      // 3. Login ke Supabase menggunakan Token dari Google
      final AuthResponse response = await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      if (response.session == null || response.user == null) {
        throw "Gagal membuat sesi Supabase";
      }

      // ==========================================================
      // 4. 🔥 SINKRONISASI USER KE BACKEND PRISMA (MENIRU WEB)
      // ==========================================================
      // Langkah ini WAJIB agar backend mengenali user ini saat scan.
      await _syncUserToBackend(response.user!);

      // 5. Simpan Session ke Local Storage HP
      final session = response.session!;
      final user = response.user!;

      final userData = {
        "id": user.id,
        "email": user.email,
        "name": user.userMetadata?['full_name'] ?? googleUser.displayName,
      };

      await SessionService.saveSession(session.accessToken, userData);

    } catch (e) {
      // print("Google Login Error: $e");
      rethrow;
    }
  }

  // ==========================================
  // HELPER: SYNC USER KE BACKEND (Backend/Prisma)
  // ==========================================
  Future<void> _syncUserToBackend(User user) async {
    try {
      final token = _supabase.auth.currentSession?.accessToken;

      // Mengarah ke endpoint sinkronisasi backend
      // Sesuaikan path '/google' dengan route yang ada di backend 'src/routes/auth.ts'
      final url = Uri.parse('${AppConstants.authBaseUrl}/google');

      print("🔄 Melakukan Sync User ke Backend: ${user.email}");

      final res = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token' // Kirim Token Supabase
        },
        body: jsonEncode({
          'email': user.email,
          'name': user.userMetadata?['full_name'] ?? user.email?.split('@')[0] ?? 'User',
          'googleId': user.id, // ID User dari Supabase
        }),
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        print("✅ User berhasil disinkronisasi ke Backend Prisma");
      } else {
        print("⚠️ Gagal sync user (Code ${res.statusCode}): ${res.body}");
      }
    } catch (e) {
      print("⚠️ Error koneksi sync user: $e");
    }
  }

  // Method Logout
  Future<void> logout() async {
    await _supabase.auth.signOut();
    await GoogleSignIn().signOut();
    await SessionService.clearSession();
  }
}