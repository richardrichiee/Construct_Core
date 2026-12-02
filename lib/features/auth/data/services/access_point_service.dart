import 'package:dio/dio.dart';
import '../../../../core/network/app_urls.dart';
import '../../../../core/storage/local_storage_service.dart';

class AccessPointResult {
  final bool isSuccess;
  final String? accessPoint;
  final String? companyImageUrl;
  final String? baseUrl;
  final String? errorMessage;

  AccessPointResult({
    required this.isSuccess,
    this.accessPoint,
    this.companyImageUrl,
    this.baseUrl,
    this.errorMessage,
  });
}

class AccessPointService {
  final Dio _dio;

  AccessPointService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
              ),
            );

  Future<String?> ensureCompanyImageUrl() async {
    try {
      final cachedUrl = await LocalStorageService.getCompanyImageUrl();
      if (cachedUrl != null && cachedUrl.isNotEmpty) {
        return cachedUrl;
      }
      final accessId = await LocalStorageService.getAccessId();
      if (accessId == null || accessId.isEmpty) return null;
      final res = await fetchAccessPoint(accessId);
      return res.companyImageUrl;
    } catch (_) {
      return null;
    }
  }

  Future<AccessPointResult> fetchAccessPoint(String accessId) async {
    try {
      final url = AppUrls.getAccessPointUrl(accessId);
      final response = await _dio.get(
        url,
        options: Options(headers: {'Accept': 'application/json'}),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data['value'] != null &&
            data['value'] is List &&
            (data['value'] as List).isNotEmpty) {
          final firstItem = (data['value'] as List).first;
          final accessPoint = firstItem['AccessPoint'] as String?;
          final companyImageUrl = firstItem['CompanyImageUrl'] as String?;
          final rawBaseUrl = firstItem['BaseUrl'] ??
              firstItem['baseUrl'] ??
              firstItem['BaseURL'];
          final baseUrlStr = rawBaseUrl?.toString().trim();
          final normalizedBaseUrl =
              (baseUrlStr != null && baseUrlStr.isNotEmpty)
                  ? AppUrls.normalizeBaseUrl(baseUrlStr)
                  : null;

          if (accessPoint != null && accessPoint.isNotEmpty) {
            final oldAccessPoint = await LocalStorageService.getAccessPoint();
            if (oldAccessPoint != null &&
                oldAccessPoint.toLowerCase() != accessPoint.toLowerCase()) {
              await LocalStorageService.clearUserSession();
              await LocalStorageService.clearBiometricCredentials();
            }
            // Save to secure local storage
            await LocalStorageService.saveAccessPoint(accessPoint);
            await LocalStorageService.saveAccessId(accessId);
            if (companyImageUrl != null && companyImageUrl.isNotEmpty) {
              await LocalStorageService.saveCompanyImageUrl(companyImageUrl);
            }
            if (normalizedBaseUrl != null) {
              await LocalStorageService.saveBaseUrl(normalizedBaseUrl);
            } else {
              await LocalStorageService.clearBaseUrl();
            }

            return AccessPointResult(
              isSuccess: true,
              accessPoint: accessPoint,
              companyImageUrl: companyImageUrl,
              baseUrl: normalizedBaseUrl ?? AppUrls.baseUrl,
            );
          }
        }

        if (data['error'] != null && data['error']['message'] != null) {
          return AccessPointResult(
            isSuccess: false,
            errorMessage: data['error']['message'].toString(),
          );
        }
      }

      return AccessPointResult(
        isSuccess: false,
        errorMessage: 'Invalid Access ID or company not found.',
      );
    } catch (e) {
      return AccessPointResult(
        isSuccess: false,
        errorMessage:
            'Unable to connect to server. Please check your internet connection.',
      );
    }
  }
}
