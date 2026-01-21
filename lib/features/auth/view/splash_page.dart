import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/session_service.dart';
import '../../navigation/view/main_page.dart';
import 'login_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    // Delay sedikit untuk estetika (agar logo terlihat)
    await Future.delayed(const Duration(seconds: 2));

    final token = await SessionService.getToken();
    if (!mounted) return;

    if (token != null) {
      // Jika user sudah login, arahkan ke Main Page (Dashboard)
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainPage()));
    } else {
      // Jika belum, arahkan ke Login Page
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary, // Warna Hijau CarbonScan (#1A6B41)
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo Putih (Pastikan punya versi logo untuk background gelap,
            // atau gunakan logo biasa di dalam Container putih bundar jika perlu)
            // Di sini saya asumsi logo.png cocok atau kita bungkus dengan Container putih
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Image.asset(
                'assets/logo.png',
                width: 80,
                height: 80,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "CarbonScan",
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 48),
            // Loading Indicator Putih
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}