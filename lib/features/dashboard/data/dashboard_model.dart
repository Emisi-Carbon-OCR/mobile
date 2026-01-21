class DashboardData {
  final double totalEmisi;
  final List<MonthlyEmission> monthlyEmissionData;
  final List<CategoryEmission> categoryEmissionData;

  DashboardData({required this.totalEmisi, required this.monthlyEmissionData, required this.categoryEmissionData});

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      totalEmisi: (json['totalEmisi'] ?? 0).toDouble(),
      monthlyEmissionData: (json['monthlyEmissionData'] as List).map((e) => MonthlyEmission.fromJson(e)).toList(),
      categoryEmissionData: (json['categoryEmissionData'] as List).map((e) => CategoryEmission.fromJson(e)).toList(),
    );
  }
}

class MonthlyEmission {
  final String month;
  final double emisi;
  MonthlyEmission({required this.month, required this.emisi});
  factory MonthlyEmission.fromJson(Map<String, dynamic> json) => MonthlyEmission(month: json['month'] ?? '', emisi: (json['emisi'] ?? 0).toDouble());
}

class CategoryEmission {
  final String name;
  final double value;
  CategoryEmission({required this.name, required this.value});
  factory CategoryEmission.fromJson(Map<String, dynamic> json) => CategoryEmission(name: json['name'] ?? '', value: (json['value'] ?? 0).toDouble());
}