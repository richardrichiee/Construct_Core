enum MenuModuleType {
  employeeDashboard,
  summaryDashboard,
  claim,
  leave,
  leaveCancellation,
  attendance,
  notifications,
  unknown,
}

class MenuItemModel {
  final int value;
  final String name;
  final bool isDashboard;

  const MenuItemModel({
    required this.value,
    required this.name,
    this.isDashboard = false,
  });

  static bool _parseBoolFlag(dynamic raw) {
    if (raw == null) return false;
    if (raw is bool) return raw;
    if (raw is num) return raw != 0;
    final s = raw.toString().trim().toLowerCase();
    return s == '1' || s == 'true';
  }

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    final rawVal =
        json['Value'] ?? json['value'] ?? json['MenuCode'] ?? json['ID'] ?? 0;
    final parsedVal = rawVal is int
        ? rawVal
        : int.tryParse(rawVal.toString()) ?? 0;
    final rawName =
        json['Name'] ?? json['name'] ?? json['MenuName'] ?? json['Title'] ?? '';
    final rawDash =
        json['DashBoard'] ?? json['Dashboard'] ?? json['dashboard'];

    return MenuItemModel(
      value: parsedVal,
      name: rawName.toString().trim(),
      isDashboard: _parseBoolFlag(rawDash),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Value': value,
      'Name': name,
      'DashBoard': isDashboard ? 1 : 0,
    };
  }

  MenuModuleType get moduleType {
    final lower = name.trim().toLowerCase();
    final compact = lower.replaceAll(RegExp(r'\s+'), '');
    if (value == 6002 || compact.contains('employeedashboard')) {
      return MenuModuleType.employeeDashboard;
    }
    if (isDashboard ||
        value == 6000 ||
        value == 6001 ||
        lower.contains('summary') ||
        compact.contains('dashboard')) {
      return MenuModuleType.summaryDashboard;
    }
    if (value == 5121 ||
        value == 15 ||
        lower.contains('claim') ||
        lower.contains('expense')) {
      return MenuModuleType.claim;
    }
    if (value == 5106 ||
        value == 5102 ||
        lower.contains('cancellation') ||
        (lower.contains('leave') && lower.contains('cancel'))) {
      return MenuModuleType.leaveCancellation;
    }
    if (value == 5105 ||
        value == 19 ||
        lower.contains('leave') ||
        lower == 'application' ||
        lower.contains('application')) {
      return MenuModuleType.leave;
    }
    if (value == 5057 || lower.contains('attendance')) {
      return MenuModuleType.attendance;
    }
    if (lower.contains('notification') ||
        lower.contains('inbox') ||
        lower.contains('approval')) {
      return MenuModuleType.notifications;
    }
    return MenuModuleType.unknown;
  }
}

