import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../viewmodel/history_viewmodel.dart';
import '../data/history_model.dart';
import 'history_detail_page.dart';

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(historyViewModelProvider.notifier).loadHistory());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(historyViewModelProvider);
    final isFiltered = state.selectedDate != null;

    // Hitung Total dari data yang TAMPIL (Filtered)
    final double totalEmisiFiltered = state.filteredData.fold(0, (sum, item) => sum + item.totalKarbon);

    return Scaffold(
      backgroundColor: AppColors.background,
      // AppBar sudah di MainPage, tapi kalau embedded false (stand-alone), bisa pakai scaffold ini.
      // Kita asumsikan ini embedded di MainPage, jadi body only.
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(historyViewModelProvider.notifier).loadHistory();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===========================
              // 1. SUMMARY CARD (Green)
              // ===========================
              if (state.filteredData.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF254B37), Color(0xFF1D3A2A)], // Gradient sesuai Web
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF254B37).withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Total Perhitungan", style: TextStyle(color: Colors.white70, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text("${state.filteredData.length}", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                            Text(isFiltered ? "dari tanggal dipilih" : "dari semua waktu", style: const TextStyle(color: Colors.white60, fontSize: 10)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Total Emisi", style: TextStyle(color: Colors.white70, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(totalEmisiFiltered.toStringAsFixed(2), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                            const Text("kg CO₂e", style: TextStyle(color: Colors.white60, fontSize: 10)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // ===========================
              // 2. CALENDAR WIDGET (Top)
              // ===========================
              // Di Web ini di sidebar kanan (desktop) atau stack (mobile).
              // Di Mobile App, kita taruh di atas List.
              _buildCalendar(context, ref, state),
              const SizedBox(height: 24),

              // ===========================
              // 3. LIST DATA
              // ===========================

              // EMPTY STATE (Filtered)
              if (state.filteredData.isEmpty && state.allData.isNotEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        const Icon(Icons.search_off, size: 48, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text("Tidak ada data", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 8),
                        const Text("Tidak ada riwayat untuk tanggal yang dipilih.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                        TextButton(
                          onPressed: () => ref.read(historyViewModelProvider.notifier).resetFilter(),
                          child: const Text("Lihat Semua Data", style: TextStyle(color: AppColors.primary)),
                        )
                      ],
                    ),
                  ),
                )

              // EMPTY STATE (Total)
              else if (state.allData.isEmpty && !state.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        Icon(Icons.assignment_outlined, size: 48, color: Colors.grey),
                        SizedBox(height: 16),
                        Text("Belum Ada Riwayat", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        SizedBox(height: 8),
                        Text("Mulai hitung jejak karbon Anda sekarang.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                )

              // LIST ITEMS
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.filteredData.length,
                  separatorBuilder: (_,__) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final item = state.filteredData[i];
                    return _buildHistoryCard(context, item);
                  },
                ),

              const SizedBox(height: 80), // Spacer bawah
            ],
          ),
        ),
      ),
    );
  }

  // WIDGET KALENDER CUSTOM (Sesuai Web)
  Widget _buildCalendar(BuildContext context, WidgetRef ref, HistoryState state) {
    final now = state.focusedMonth;
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
    final firstDayDate = DateTime(now.year, now.month, 1);
    final startDayOfWeek = firstDayDate.weekday % 7; // 0 = Sunday, etc (Sesuai web logic)

    // Cek tanggal mana saja yang punya data (untuk visual bold)
    final Set<int> daysWithData = {};
    for (var item in state.allData) {
      if (item.createdAt.year == now.year && item.createdAt.month == now.month) {
        daysWithData.add(item.createdAt.day);
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1F2937), // Gray-800 sesuai Web
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // Header Bulan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: Colors.white),
                onPressed: () => ref.read(historyViewModelProvider.notifier).changeMonth(-1),
              ),
              Text(
                DateFormat('MMMM yyyy', 'id_ID').format(now),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: Colors.white),
                onPressed: () => ref.read(historyViewModelProvider.notifier).changeMonth(1),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Nama Hari
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: ["MIN", "SEN", "SEL", "RAB", "KAM", "JUM", "SAB"].map((d) =>
                Expanded(child: Center(child: Text(d, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.w500))))
            ).toList(),
          ),
          const SizedBox(height: 8),

          // Grid Tanggal
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: startDayOfWeek + daysInMonth,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
            itemBuilder: (context, index) {
              if (index < startDayOfWeek) return const SizedBox(); // Kosong sebelum tanggal 1

              final day = index - startDayOfWeek + 1;
              final hasData = daysWithData.contains(day);
              final isSelected = state.selectedDate != null &&
                  state.selectedDate!.year == now.year &&
                  state.selectedDate!.month == now.month &&
                  state.selectedDate!.day == day;

              return GestureDetector(
                onTap: () {
                  ref.read(historyViewModelProvider.notifier).selectDate(DateTime(now.year, now.month, day));
                },
                child: Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.orange // Orange selection
                        : hasData ? Colors.white.withOpacity(0.1) : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      "$day",
                      style: TextStyle(
                        color: isSelected ? Colors.white : (hasData ? Colors.white : Colors.white38),
                        fontWeight: hasData || isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          // Legend / Reset
          if (state.selectedDate != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => ref.read(historyViewModelProvider.notifier).resetFilter(),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.grey),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("Reset Filter"),
                ),
              ),
            )
        ],
      ),
    );
  }

  // WIDGET ITEM LIST
  Widget _buildHistoryCard(BuildContext context, HistoryItem item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('dd MMMM yyyy', 'id_ID').format(item.createdAt),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Text("Total Emisi: ", style: TextStyle(fontSize: 12, color: Colors.grey)),
                  Text(
                      "${item.totalKarbon.toStringAsFixed(2)} kg CO₂e",
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)
                  ),
                ],
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryDetailPage(id: item.id)));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
              visualDensity: VisualDensity.compact,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("Detail", style: TextStyle(fontSize: 12)),
          )
        ],
      ),
    );
  }
}