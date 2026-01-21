import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_colors.dart';
import '../viewmodel/dashboard_viewmodel.dart';
import '../data/dashboard_model.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  // Palet warna modern (Mirip Web)
  final List<Color> chartColors = [
    const Color(0xFFEF4444), // Red
    const Color(0xFFF59E0B), // Amber
    const Color(0xFF10B981), // Emerald
    const Color(0xFF3B82F6), // Blue
    const Color(0xFF8B5CF6), // Violet
    const Color(0xFFEC4899), // Pink
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(dashboardViewModelProvider.notifier).loadDashboard());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(dashboardViewModelProvider.notifier).loadDashboard();
        },
        child: state is DashboardLoading
            ? Container(color: Colors.white, child: const Center(child: CircularProgressIndicator(color: AppColors.primary),),)
            : state is DashboardError
            ? Center(child: Text(state.message))
            : state is DashboardSuccess
            ? _buildDashboardContent(state.data)
            : const SizedBox(),
      ),
    );
  }

  Widget _buildDashboardContent(DashboardData data) {
    // 1. Rata-rata Bulanan
    double avgEmisi = 0;
    if (data.monthlyEmissionData.isNotEmpty) {
      double sum = data.monthlyEmissionData.fold(0, (prev, item) => prev + item.emisi);
      avgEmisi = sum / data.monthlyEmissionData.length;
    }

    // 2. Emisi Tertinggi
    double maxEmisi = 0;
    if (data.monthlyEmissionData.isNotEmpty) {
      for (var item in data.monthlyEmissionData) {
        if (item.emisi > maxEmisi) maxEmisi = item.emisi;
      }
    }

    // 3. Total Kategori
    int totalKategori = data.categoryEmissionData.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // STATS GRID
          LayoutBuilder(
            builder: (context, constraints) {
              double width = (constraints.maxWidth - 16) / 2;
              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildStatCard("Total Emisi", data.totalEmisi, "kg CO₂e", width),
                  _buildStatCard("Rata-rata Bulanan", avgEmisi, "kg CO₂e", width),
                  _buildStatCard("Emisi Tertinggi", maxEmisi, "kg CO₂e", width),
                  _buildStatCard("Kategori Aktif", totalKategori.toDouble(), "kategori", width, isInteger: true),
                ],
              );
            },
          ),

          const SizedBox(height: 24),

          // LINE CHART (Tren Emisi)
          _buildCardContainer(
            title: "Tren Emisi Bulanan",
            subtitle: "Perbandingan emisi dari bulan ke bulan",
            child: SizedBox(
              height: 320,
              child: _buildLineChart(data.monthlyEmissionData),
            ),
          ),

          const SizedBox(height: 24),

          // PIE CHART (Distribusi)
          _buildCardContainer(
            title: "Distribusi Kategori",
            subtitle: "Komposisi emisi per kategori",
            child: SizedBox(
              height: 300,
              child: _buildPieChart(data.categoryEmissionData),
            ),
          ),

          const SizedBox(height: 100),
        ],
      ),
    );
  }

  // ==========================================
  // WIDGET HELPERS
  // ==========================================

  Widget _buildStatCard(String title, double value, String unit, double width, {bool isInteger = false}) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey, letterSpacing: 0.5),
          ),
          const SizedBox(height: 4),
          Text(
            isInteger ? value.toInt().toString() : value.toStringAsFixed(2),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textMain),
          ),
          Text(unit, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildCardContainer({required String title, required String subtitle, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textMain)),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }

  // ==========================================
  // CHART BUILDERS
  // ==========================================

  Widget _buildLineChart(List<MonthlyEmission> data) {
    if (data.isEmpty) return const Center(child: Text("Tidak ada data"));

    // Cari nilai max untuk menentukan skala Y
    double maxY = 0;
    for (var d in data) {
      if (d.emisi > maxY) maxY = d.emisi;
    }
    maxY = maxY * 1.2; // Buffer 20%
    if (maxY == 0) maxY = 10;

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 5,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey.shade100,
            strokeWidth: 1,
            dashArray: [5, 5],
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),

          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 1,
              getTitlesWidget: (value, meta) {
                int index = value.toInt();
                if (index >= 0 && index < data.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      data[index].month.substring(0, 3),
                      style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w500),
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),

          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: maxY / 5,
              getTitlesWidget: (value, meta) {
                if (value == 0) return const Text('');
                return Text(
                  value >= 1000 ? '${(value/1000).toStringAsFixed(1)}k' : value.toInt().toString(),
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                  textAlign: TextAlign.right,
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),

        // 🔥 UPDATE PERBAIKAN DI SINI:
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            // GANTI tooltipBgColor MENJADI getTooltipColor
            getTooltipColor: (touchedSpot) => Colors.blueAccent,

            tooltipRoundedRadius: 8,
            getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
              return touchedBarSpots.map((barSpot) {
                final flSpot = barSpot;
                return LineTooltipItem(
                  '${data[flSpot.x.toInt()].month}\n',
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  children: [
                    TextSpan(
                      text: '${flSpot.y.toStringAsFixed(2)} kg',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.normal, fontSize: 12),
                    ),
                  ],
                );
              }).toList();
            },
          ),
        ),

        lineBarsData: [
          LineChartBarData(
            spots: data.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.emisi)).toList(),
            isCurved: true,
            color: AppColors.primary,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                radius: 4,
                color: Colors.white,
                strokeWidth: 2,
                strokeColor: AppColors.primary,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.primary.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChart(List<CategoryEmission> data) {
    if (data.isEmpty) return const Center(child: Text("Tidak ada data"));

    double total = _totalValue(data);

    return Row(
      children: [
        // CHART
        Expanded(
          flex: 3,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: data.asMap().entries.map((e) {
                final index = e.key;
                final item = e.value;
                final color = chartColors[index % chartColors.length];
                final percent = (item.value / total) * 100;

                return PieChartSectionData(
                  color: color,
                  value: item.value,
                  title: percent > 5 ? '${percent.toStringAsFixed(0)}%' : '',
                  radius: 50,
                  titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                );
              }).toList(),
            ),
          ),
        ),

        // LEGEND
        Expanded(
          flex: 2,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: data.asMap().entries.map((e) {
              final percent = (e.value.value / total) * 100;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: chartColors[e.key % chartColors.length],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.value.name,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            "${percent.toStringAsFixed(1)}%",
                            style: const TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  double _totalValue(List<CategoryEmission> data) {
    return data.fold(0, (sum, item) => sum + item.value);
  }
}