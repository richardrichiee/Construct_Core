class DashboardSummaryModel {
  final double totalPayables;
  final double totalReceivables;
  final double totalProjects;
  final double profit;
  final double dailyWage;

  const DashboardSummaryModel({
    required this.totalPayables,
    required this.totalReceivables,
    required this.totalProjects,
    required this.profit,
    required this.dailyWage,
  });

  static double _parseDouble(dynamic raw) {
    if (raw == null) return 0.0;
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw.toString().trim()) ?? 0.0;
  }

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      totalPayables: _parseDouble(json['TotalPayables']),
      totalReceivables: _parseDouble(json['TotalReceivables']),
      totalProjects: _parseDouble(json['TotalProjects']),
      profit: _parseDouble(json['Profit']),
      dailyWage: _parseDouble(json['DailyWage']),
    );
  }
}

class DashboardDetailItemModel {
  final String title;
  final double balanceTotal;
  final String? labourGroupId;
  final int? page;

  const DashboardDetailItemModel({
    required this.title,
    required this.balanceTotal,
    this.labourGroupId,
    this.page,
  });

  static double _parseDouble(dynamic raw) {
    if (raw == null) return 0.0;
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw.toString().trim()) ?? 0.0;
  }

  factory DashboardDetailItemModel.fromJson(Map<String, dynamic> json) {
    final rawTitle =
        json['Account'] ??
        json['Group'] ??
        json['Name'] ??
        json['Title'] ??
        '';
    final rawPage = json['Page'];
    return DashboardDetailItemModel(
      title: rawTitle.toString().trim(),
      balanceTotal: _parseDouble(json['BalanceTotal']),
      labourGroupId: json['LabourGroupID']?.toString(),
      page: rawPage is int ? rawPage : int.tryParse(rawPage?.toString() ?? ''),
    );
  }
}
