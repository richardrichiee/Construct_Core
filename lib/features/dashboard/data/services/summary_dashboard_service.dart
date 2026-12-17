import 'package:dio/dio.dart';

import '../../../../core/network/app_urls.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../models/summary_dashboard_model.dart';

class SummaryDashboardService {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  Future<DashboardSummaryModel?> fetchSummary() async {
    final accessPoint = await LocalStorageService.getAccessPoint();
    final user = await LocalStorageService.getUser();
    if (accessPoint == null || accessPoint.trim().isEmpty || user == null) {
      return null;
    }

    final url = AppUrls.getMobileDashboardUrl(
      accessPoint: accessPoint.trim(),
      userId: user.userId,
      type: 'summary',
    );

    final response = await _dio.get(
      url,
      options: Options(headers: {'Accept': 'application/json'}),
    );

    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      if (data is Map && data['value'] is List) {
        final list = data['value'] as List;
        if (list.isNotEmpty && list.first is Map) {
          return DashboardSummaryModel.fromJson(
            Map<String, dynamic>.from(list.first as Map),
          );
        }
      }
    }
    return null;
  }

  Future<List<DashboardDetailItemModel>> fetchDetails(String type) async {
    final accessPoint = await LocalStorageService.getAccessPoint();
    final user = await LocalStorageService.getUser();
    if (accessPoint == null || accessPoint.trim().isEmpty || user == null) {
      return [];
    }

    final url = AppUrls.getMobileDashboardUrl(
      accessPoint: accessPoint.trim(),
      userId: user.userId,
      type: type,
    );

    final response = await _dio.get(
      url,
      options: Options(headers: {'Accept': 'application/json'}),
    );

    if (response.statusCode == 200 && response.data != null) {
      final data = response.data;
      if (data is Map && data['value'] is List) {
        return (data['value'] as List)
            .whereType<Map>()
            .map(
              (item) => DashboardDetailItemModel.fromJson(
                Map<String, dynamic>.from(item),
              ),
            )
            .toList();
      }
    }
    return [];
  }
}
