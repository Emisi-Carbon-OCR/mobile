import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../viewmodel/history_viewmodel.dart';
import '../data/history_model.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> _openLindungiHutan() async {
  final uri = Uri.parse('https://lindungihutan.com/');
  if (!await launchUrl(
    uri,
    mode: LaunchMode.externalApplication,
  )) {
    debugPrint('Gagal membuka link Lindungi Hutan');
  }
}

class HistoryDetailPage extends ConsumerWidget {
  final String id;
  const HistoryDetailPage({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(historyDetailProvider(id));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Detail Riwayat"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: detailAsync.when(
        loading: () => Container(color: Colors.white, child: const Center(child: CircularProgressIndicator(color: AppColors.primary),),),
        error: (e, _) => Center(child: Text("Error: $e")),
        data: (item) => SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Total Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(item.createdAt),
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.totalKarbon.toStringAsFixed(2),
                      style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold),
                    ),
                    const Text("kg CO₂e", style: TextStyle(color: Colors.white, fontSize: 14)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // TABEL DETAIL
              const Text("Rincian Emisi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              if (item.details.isNotEmpty)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      // Header
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                        ),
                        child: const Row(
                          children: [
                            Expanded(flex: 2, child: Text("Produk", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                            Expanded(child: Text("Kategori", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                            Expanded(child: Text("Emisi", textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                          ],
                        ),
                      ),
                      // List Items
                      ...item.details.map((d) => Container(
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
                        ),
                        child: Row(
                          children: [
                            Expanded(flex: 2, child: Text(d.produk, style: const TextStyle(fontSize: 13))),
                            Expanded(child: Text(d.kategori, style: const TextStyle(fontSize: 13, color: Colors.grey))),
                            Expanded(child: Text(d.emisi.toStringAsFixed(2), textAlign: TextAlign.right, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
                          ],
                        ),
                      )),
                    ],
                  ),
                )
              else
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text("Tidak ada detail item."),
                ),

              const SizedBox(height: 24),

              // CARBON OFFSET
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Estimasi Biaya Carbon Offset", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                    const SizedBox(height: 8),
                    Text(
                      "Rp ${(item.totalKarbon * 30).toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}",
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textMain),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _openLindungiHutan,
                      borderRadius: BorderRadius.circular(8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.forest_outlined, size: 16, color: AppColors.primary),
                          SizedBox(width: 8),
                          Text(
                            "Platform: Lindungi Hutan",
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.primary,
                              decoration: TextDecoration.underline,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}