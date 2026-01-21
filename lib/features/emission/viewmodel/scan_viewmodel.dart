import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/scan_repository.dart';

enum ScanStep { upload, editing, result }

class ScanState {
  final bool isLoading;
  final String? error;
  final ScanStep currentStep;
  final File? imageFile;
  final List<ScanItem> scannedItems;
  final AiCalculationResult? result;

  ScanState({
    this.isLoading = false,
    this.error,
    this.currentStep = ScanStep.upload,
    this.imageFile,
    this.scannedItems = const [],
    this.result
  });

  ScanState copyWith({
    bool? isLoading,
    String? error,
    ScanStep? step,
    File? img,
    List<ScanItem>? items,
    AiCalculationResult? res
  }) {
    return ScanState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentStep: step ?? this.currentStep,
      imageFile: img ?? this.imageFile,
      scannedItems: items ?? this.scannedItems,
      result: res ?? this.result,
    );
  }
}

class ScanViewModel extends StateNotifier<ScanState> {
  final ScanRepository _repo;
  ScanViewModel(this._repo) : super(ScanState());

  // KONVERSI SESUAI WEB (app/upload/page.tsx)
  final Map<String, double> unitToKg = {
    'kg': 1.0,
    'gram': 0.001,
    'liter': 1.0,
    'ml': 0.001,
    'pcs': 0.05, // Asumsi 1 pcs = 50 gram
  };

  void pickFile(File file) {
    state = state.copyWith(img: file, error: null);
  }

  void resetFile() {
    state = state.copyWith(img: null, error: null);
  }

  Future<void> processImage() async {
    if (state.imageFile == null) return;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final products = await _repo.predictImage(state.imageFile!);
      state = state.copyWith(
          isLoading: false,
          items: products.map((e) => ScanItem(produk: e)).toList(),
          step: ScanStep.editing
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void updateItemQuantity(int index, String val) {
    final items = [...state.scannedItems];
    items[index].quantity = val;
    state = state.copyWith(items: items);
  }

  void updateItemUnit(int index, String val) {
    final items = [...state.scannedItems];
    items[index].unit = val;
    state = state.copyWith(items: items);
  }

  Future<void> calculateAndSave() async {
    // Validasi input
    if (state.scannedItems.any((e) => e.quantity.isEmpty)) {
      state = state.copyWith(error: "Harap isi semua jumlah barang");
      return;
    }

    state = state.copyWith(isLoading: true, error: null);
    try {
      // 1. Siapkan Payload (Konversi ke KG)
      final payload = state.scannedItems.map((e) {
        final qty = double.tryParse(e.quantity) ?? 0;
        final multiplier = unitToKg[e.unit] ?? 1.0;
        return {
          "produk": e.produk,
          "berat_kg": qty * multiplier
        };
      }).toList();

      // 2. Hitung Emisi via AI
      final res = await _repo.calculateCarbon(payload);

      // 3. Simpan ke Backend Utama
      await _repo.submitEmission(res.totalKarbon, res.details);

      state = state.copyWith(isLoading: false, res: res, step: ScanStep.result);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void reset() => state = ScanState();
}

final scanRepositoryProvider = Provider((ref) => ScanRepository());
final scanViewModelProvider = StateNotifierProvider.autoDispose<ScanViewModel, ScanState>((ref) {
  return ScanViewModel(ref.read(scanRepositoryProvider));
});