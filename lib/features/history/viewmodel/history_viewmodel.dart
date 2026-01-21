import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/history_model.dart';
import '../data/history_repository.dart';

// State yang lebih kompleks untuk handle Filter & Kalender
class HistoryState {
  final bool isLoading;
  final List<HistoryItem> allData;      // Data mentah dari API
  final List<HistoryItem> filteredData; // Data setelah difilter tanggal

  final DateTime? selectedDate;         // Tanggal yang dipilih user
  final DateTime focusedMonth;          // Bulan yang sedang ditampilkan di kalender

  HistoryState({
    this.isLoading = false,
    this.allData = const [],
    this.filteredData = const [],
    this.selectedDate,
    required this.focusedMonth,
  });

  HistoryState copyWith({
    bool? isLoading,
    List<HistoryItem>? allData,
    List<HistoryItem>? filteredData,
    DateTime? selectedDate,
    DateTime? focusedMonth, // Nullable untuk parameter, tapi di state wajib ada value
  }) {
    return HistoryState(
      isLoading: isLoading ?? this.isLoading,
      allData: allData ?? this.allData,
      filteredData: filteredData ?? this.filteredData,
      selectedDate: selectedDate, // Bisa null (reset filter)
      focusedMonth: focusedMonth ?? this.focusedMonth,
    );
  }
}

class HistoryViewModel extends StateNotifier<HistoryState> {
  final HistoryRepository _repo;

  HistoryViewModel(this._repo)
      : super(HistoryState(focusedMonth: DateTime.now()));

  Future<void> loadHistory() async {
    state = state.copyWith(isLoading: true);
    try {
      final data = await _repo.getList();
      // Urutkan dari yang terbaru
      data.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      state = state.copyWith(
        isLoading: false,
        allData: data,
        filteredData: data, // Awalnya tampilkan semua
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, allData: [], filteredData: []);
    }
  }

  // ================= LOGIKA KALENDER =================

  // Ganti Bulan (Next/Prev)
  void changeMonth(int increment) {
    final newMonth = DateTime(state.focusedMonth.year, state.focusedMonth.month + increment, 1);
    state = state.copyWith(focusedMonth: newMonth);
  }

  // Pilih Tanggal untuk Filter
  void selectDate(DateTime date) {
    // Toggle: Jika klik tanggal yang sama, batalkan filter
    if (state.selectedDate != null &&
        state.selectedDate!.year == date.year &&
        state.selectedDate!.month == date.month &&
        state.selectedDate!.day == date.day) {
      resetFilter();
      return;
    }

    // Filter Data
    final filtered = state.allData.where((item) {
      return item.createdAt.year == date.year &&
          item.createdAt.month == date.month &&
          item.createdAt.day == date.day;
    }).toList();

    state = state.copyWith(
      selectedDate: date,
      filteredData: filtered,
    );
  }

  void resetFilter() {
    state = HistoryState(
      isLoading: false,
      allData: state.allData,
      filteredData: state.allData, // Kembalikan ke semua data
      selectedDate: null,
      focusedMonth: state.focusedMonth,
    );
  }
}

// Providers
final historyRepositoryProvider = Provider((ref) => HistoryRepository());

final historyViewModelProvider = StateNotifierProvider<HistoryViewModel, HistoryState>((ref) {
  return HistoryViewModel(ref.read(historyRepositoryProvider));
});

final historyDetailProvider = FutureProvider.family<HistoryItem, String>((ref, id) {
  return ref.read(historyRepositoryProvider).getDetail(id);
});