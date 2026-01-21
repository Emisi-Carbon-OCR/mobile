// ================= MODELS =================

class HistoryItem {
  final String id;
  final double totalKarbon;
  final DateTime createdAt;
  final List<HistoryDetailItem> details;

  HistoryItem({
    required this.id,
    required this.totalKarbon,
    required this.createdAt,
    required this.details,
  });

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      id: json['id'] ?? '',
      totalKarbon: (json['totalKarbon'] ?? json['total_karbon'] ?? 0).toDouble(),
      createdAt: DateTime.parse(json['createdAt']),
      details: (json['details'] as List<dynamic>?)
              ?.map((e) => HistoryDetailItem.fromJson(e))
              .toList()
          ?? [],
    );
  }
}

class HistoryDetailItem {
  final String produk;
  final double emisi;
  final String kategori;

  HistoryDetailItem({
    required this.produk,
    required this.emisi,
    required this.kategori,
  });

  factory HistoryDetailItem.fromJson(Map<String, dynamic> json) {
    return HistoryDetailItem(
      produk: json['produk'] ?? '',
      emisi: (json['emisi'] ?? 0).toDouble(),
      kategori: json['kategori'] ?? 'Lainnya',
    );
  }
}
