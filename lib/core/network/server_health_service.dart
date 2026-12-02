import 'package:dio/dio.dart';
import '../storage/local_storage_service.dart';
import 'app_urls.dart';

class ServerHealthResult {
  final bool isReachable;
  final String message;

  const ServerHealthResult({
    required this.isReachable,
    this.message = '',
  });
}

class ServerHealthService {
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 6),
      receiveTimeout: const Duration(seconds: 6),
    ),
  );

  /// Verifies that both the device network and the backend API server respond.
  static Future<ServerHealthResult> checkServerReachable() async {
    try {
      final accessPoint = await LocalStorageService.getAccessPoint();
      final user = await LocalStorageService.getUser();

      final String probeUrl;
      if (accessPoint != null && accessPoint.isNotEmpty && user != null) {
        probeUrl = AppUrls.getBranchListUrl(
          accessPoint: accessPoint,
          userId: user.userId,
        );
      } else {
        probeUrl = AppUrls.baseUrl;
      }

      final response = await _dio.get(
        probeUrl,
        options: Options(
          headers: {'Accept': 'application/json'},
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      final status = response.statusCode ?? 0;
      if (status >= 200 && status < 500) {
        return const ServerHealthResult(isReachable: true);
      }

      return const ServerHealthResult(
        isReachable: false,
        message: 'Server is currently unavailable. Please try again later.',
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return const ServerHealthResult(
          isReachable: false,
          message:
              'Server is not responding. Please check your internet connection and try again.',
        );
      }
      if (e.type == DioExceptionType.badResponse &&
          (e.response?.statusCode ?? 0) >= 500) {
        return const ServerHealthResult(
          isReachable: false,
          message: 'Server is currently down. Please try again later.',
        );
      }
      return const ServerHealthResult(
        isReachable: false,
        message:
            'Unable to connect to server. Please check your internet connection.',
      );
    } catch (_) {
      return const ServerHealthResult(
        isReachable: false,
        message:
            'Unable to connect to server. Please check your internet connection.',
      );
    }
  }
}
