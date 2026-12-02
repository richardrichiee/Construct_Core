import 'package:dio/dio.dart';
import '../../../../core/network/app_urls.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../models/branch_model.dart';

class BranchService {
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  Future<List<BranchModel>> fetchBranches({
    bool allowCacheFallback = true,
  }) async {
    try {
      final accessPoint = await LocalStorageService.getAccessPoint();
      if (accessPoint == null || accessPoint.isEmpty) {
        return allowCacheFallback ? await LocalStorageService.getBranches() : [];
      }
      final user = await LocalStorageService.getUser();
      final userId = user?.userId ?? 2;

      final url = AppUrls.getBranchListUrl(
        accessPoint: accessPoint,
        userId: userId,
      );

      final response = await _dio.get(
        url,
        options: Options(headers: {'Accept': 'application/json'}),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data['value'] != null && data['value'] is List) {
          final list = data['value'] as List;
          final serverBranches = list
              .map((item) => BranchModel.fromJson(item as Map<String, dynamic>))
              .toList();
          // Always synchronize local cache with server (even if empty)
          await LocalStorageService.saveBranches(serverBranches);
          return serverBranches;
        }
      }
    } catch (_) {}

    if (!allowCacheFallback) {
      return [];
    }

    // Fallback to locally cached branches ONLY if network request failed
    try {
      final cached = await LocalStorageService.getBranches();
      if (cached.isNotEmpty) {
        return cached;
      }
    } catch (_) {}

    return [];
  }

  Future<bool> saveBranchLocation({
    required int branchId,
    required double latitude,
    required double longitude,
    required double radius,
  }) async {
    try {
      final accessPoint = await LocalStorageService.getAccessPoint();
      if (accessPoint == null || accessPoint.isEmpty) return false;
      final user = await LocalStorageService.getUser();
      final userId = user?.userId ?? 2;

      final url = AppUrls.getSaveBranchLocationUrl(
        accessPoint: accessPoint,
        userId: userId,
        branchId: branchId,
        latitude: latitude,
        longitude: longitude,
        radius: radius,
      );

      final response = await _dio.post(
        url,
        options: Options(headers: {'Accept': 'application/json'}),
      );

      final success = response.statusCode == 200;
      if (success) {
        // Update local cached branches immediately
        try {
          final cached = await LocalStorageService.getBranches();
          final updatedList = cached.map((b) {
            if (b.value == branchId) {
              return BranchModel(
                value: b.value,
                name: b.name,
                latitude: latitude,
                longitude: longitude,
                radius: radius,
              );
            }
            return b;
          }).toList();
          await LocalStorageService.saveBranches(updatedList);
        } catch (_) {}
      }
      return success;
    } catch (e) {
      return false;
    }
  }
}
