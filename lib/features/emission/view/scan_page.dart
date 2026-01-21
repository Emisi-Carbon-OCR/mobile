import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../navigation/view/main_page.dart';
import '../viewmodel/scan_viewmodel.dart';
import '../data/scan_repository.dart';
import 'package:url_launcher/url_launcher.dart';

class ScanPage extends ConsumerWidget {
  final bool isEmbedded;
  const ScanPage({super.key, this.isEmbedded = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(scanViewModelProvider);

    // Listener Error
    ref.listen(scanViewModelProvider, (prev, next) {
      if (next.error != null && next.error != prev?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!), backgroundColor: Colors.red),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: isEmbedded ? null : AppBar(
        title: const Text("Scan Struk"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            if (state.currentStep == ScanStep.upload || state.currentStep == ScanStep.editing)
              _buildUploadSection(context, ref, state),

            if (state.currentStep == ScanStep.editing)
              _buildProductList(context, ref, state),

            if (state.currentStep == ScanStep.result && state.result != null)
              _buildResultSection(context, ref, state.result!),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  // ================= SEKSI UPLOAD =================
  Widget _buildUploadSection(BuildContext context, WidgetRef ref, ScanState state) {
    return _CardBase(
      child: Column(
        children: [
          const Text("Upload Struk Belanja", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textMain)),
          const SizedBox(height: 8),
          const Text("Unggah foto struk belanja bahan makanan Anda untuk analisis emisi karbon",
              textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 24),

          if (state.imageFile == null)
            GestureDetector(
              onTap: () => _showPicker(context, ref),
              child: CustomPaint(
                painter: _DashedBorderPainter(color: Colors.grey.shade300),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 64, height: 64,
                        decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle),
                        child: Icon(Icons.cloud_upload_outlined, size: 32, color: Colors.grey[400]),
                      ),
                      const SizedBox(height: 16),
                      const Text("Klik untuk memilih file", style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textMain)),
                      const SizedBox(height: 4),
                      const Text("Format: JPG, JPEG, PNG", style: TextStyle(fontSize: 12, color: Colors.grey)),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.upload, color: Colors.white, size: 16),
                            SizedBox(width: 8),
                            Text("Pilih File", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.description, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Struk Belanja", style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text("${(state.imageFile!.lengthSync() / 1024).toStringAsFixed(2)} KB", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                  if (state.currentStep == ScanStep.upload)
                    ElevatedButton(
                      onPressed: state.isLoading ? null : () => ref.read(scanViewModelProvider.notifier).processImage(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      child: state.isLoading
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text("Proses"),
                    ),
                  const SizedBox(width: 8),
                  if (!state.isLoading)
                    InkWell(
                      onTap: () => ref.read(scanViewModelProvider.notifier).resetFile(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.close, color: Colors.red, size: 20),
                      ),
                    ),
                ],
              ),
            )
        ],
      ),
    );
  }

  // ================= SEKSI EDIT PRODUCT =================
  Widget _buildProductList(BuildContext context, WidgetRef ref, ScanState state) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: _CardBase(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Daftar Produk Terdeteksi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textMain)),
            const Text("Masukkan jumlah dan satuan untuk setiap produk", style: TextStyle(fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 20),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.scannedItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final item = state.scannedItems[i];
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    border: Border.all(color: Colors.grey.shade200),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Expanded(flex: 3, child: Text(item.produk, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 40,
                          child: TextField(
                            keyboardType: TextInputType.number,
                            onChanged: (v) => ref.read(scanViewModelProvider.notifier).updateItemQuantity(i, v),
                            decoration: InputDecoration(
                              hintText: "Jml",
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
                              fillColor: Colors.white, filled: true,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey.shade300)),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: item.unit,
                              isExpanded: true,
                              style: const TextStyle(fontSize: 13, color: Colors.black),
                              items: ['kg', 'gram', 'liter', 'ml', 'pcs'].map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                              onChanged: (v) => ref.read(scanViewModelProvider.notifier).updateItemUnit(i, v!),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: state.isLoading ? null : () => ref.read(scanViewModelProvider.notifier).calculateAndSave(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: state.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Hitung & Simpan Emisi", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= SEKSI HASIL =================
  Widget _buildResultSection(BuildContext context, WidgetRef ref, AiCalculationResult result) {
    Map<String, double> categoryMap = {};
    for (var d in result.details) {
      categoryMap[d.kategori] = (categoryMap[d.kategori] ?? 0) + d.emisi;
    }
    double total = result.totalKarbon > 0 ? result.totalKarbon : 1;

    return _CardBase(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Hasil Analisis Emisi", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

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
                const Text("Total Emisi Karbon", style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 4),
                Text(result.totalKarbon.toStringAsFixed(2), style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                const Text("kg CO₂e", style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text("Detail Per Bahan", style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(8)),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  color: Colors.grey[100],
                  child: const Row(
                    children: [
                      Expanded(flex: 2, child: Text("Bahan", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                      Expanded(child: Text("Emisi", textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                      Expanded(child: Text("Kategori", textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                    ],
                  ),
                ),
                ...result.details.map((d) => Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(flex: 2, child: Text(d.produk, style: const TextStyle(fontSize: 13))),
                      Expanded(child: Text(d.emisi.toStringAsFixed(2), textAlign: TextAlign.right, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
                      Expanded(child: Text(d.kategori, textAlign: TextAlign.right, style: const TextStyle(fontSize: 13, color: Colors.grey))),
                    ],
                  ),
                )),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text("Distribusi Per Kategori", style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...categoryMap.entries.map((e) {
            double percent = (e.value / total);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text(e.key, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                    Text("${(percent * 100).toStringAsFixed(0)}%", style: const TextStyle(fontSize: 13, color: Colors.grey)),
                  ]),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(value: percent, backgroundColor: Colors.grey[200], color: AppColors.primary, minHeight: 8, borderRadius: BorderRadius.circular(4)),
                ],
              ),
            );
          }),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade200),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Estimasi Biaya Carbon Offset", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text("Rp ${(result.totalKarbon * 30).toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}",
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () async {
                    final uri = Uri.parse('https://lindungihutan.com');
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    }
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.forest, size: 16, color: AppColors.primary),
                      SizedBox(width: 4),
                      Text(
                        "Platform: Lindungi Hutan",
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.primary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                ref.read(scanViewModelProvider.notifier).reset();
                if (isEmbedded) {
                  ref.read(bottomNavIndexProvider.notifier).state = 0;
                } else {
                  Navigator.pop(context);
                }
              },
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              child: const Text("Selesai & Kembali"),
            ),
          ),
        ],
      ),
    );
  }

  void _showPicker(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text('Kamera'),
            onTap: () async {
              Navigator.pop(context);
              // 🔥 FIX: RESIZE GAMBAR KAMERA AGAR TIDAK KEGEDEAN & ERROR
              final img = await ImagePicker().pickImage(
                source: ImageSource.camera,
                imageQuality: 80, // Kompres
                maxWidth: 1024,   // Resize
              );
              if (img != null) ref.read(scanViewModelProvider.notifier).pickFile(File(img.path));
            },
          ),
          ListTile(
            leading: const Icon(Icons.image),
            title: const Text('Galeri'),
            onTap: () async {
              Navigator.pop(context);
              final img = await ImagePicker().pickImage(
                source: ImageSource.gallery,
                imageQuality: 80,
                maxWidth: 1024,
              );
              if (img != null) ref.read(scanViewModelProvider.notifier).pickFile(File(img.path));
            },
          ),
        ],
      ),
    );
  }
}

class _CardBase extends StatelessWidget {
  final Widget child;
  const _CardBase({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: child,
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  _DashedBorderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, size.width, size.height), const Radius.circular(16)));

    Path dashedPath = Path();
    double dashWidth = 8.0;
    double dashSpace = 4.0;
    double distance = 0.0;

    for (PathMetric pathMetric in path.computeMetrics()) {
      while (distance < pathMetric.length) {
        dashedPath.addPath(
          pathMetric.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += dashWidth + dashSpace;
      }
    }
    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}