import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:construction_app/core/network/app_urls.dart';
import 'package:construction_app/core/storage/local_storage_service.dart';
import 'package:construction_app/features/auth/data/services/access_point_service.dart';

class _StubHttpClientAdapter implements HttpClientAdapter {
  _StubHttpClientAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Map<String, dynamic> body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );
}

void main() {
  setUp(() {
    AppUrls.resetBaseUrl();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('AppUrls normalizes trailing slash and keeps GetaccessPoint on defaultBaseUrl', () {
    expect(AppUrls.baseUrl, AppUrls.defaultBaseUrl);

    AppUrls.setBaseUrl('https://tenant.example.com/CustomAPI');
    expect(AppUrls.baseUrl, 'https://tenant.example.com/CustomAPI/');
    expect(
      AppUrls.getAccessPointUrl('abcd'),
      startsWith('${AppUrls.defaultBaseUrl}api/Construction/Mobile/v1/GetaccessPoint/abcd/'),
    );
    expect(
      AppUrls.getLoginUrl(accessPoint: 'tst', loginId: 'u', password: 'p'),
      startsWith('https://tenant.example.com/CustomAPI/api/Construction/Mobile/v1/Login/tst/'),
    );
    expect(
      AppUrls.getBranchListUrl(accessPoint: 'tst', userId: 7),
      startsWith('https://tenant.example.com/CustomAPI/api/Construction/Mobile/v1/BranchList/tst/'),
    );

    AppUrls.resetBaseUrl();
    expect(AppUrls.baseUrl, AppUrls.defaultBaseUrl);
  });

  test('LocalStorageService persists BaseUrl, restores it on init, and resets on clearAll', () async {
    await LocalStorageService.saveBaseUrl('http://10.0.0.5/TenantApi');
    expect(AppUrls.baseUrl, 'http://10.0.0.5/TenantApi/');
    expect(await LocalStorageService.getBaseUrl(), 'http://10.0.0.5/TenantApi/');

    // Simulate cold restart where in-memory static _baseUrl is back to default
    AppUrls.resetBaseUrl();
    expect(AppUrls.baseUrl, AppUrls.defaultBaseUrl);

    await LocalStorageService.init();
    expect(AppUrls.baseUrl, 'http://10.0.0.5/TenantApi/');

    await LocalStorageService.clearAll();
    expect(AppUrls.baseUrl, AppUrls.defaultBaseUrl);
    expect(await LocalStorageService.getBaseUrl(), isNull);
  });

  test('AccessPointService saves returned BaseUrl and resets to default when omitted', () async {
    Uri? requestedUri;
    final dio = Dio();
    dio.httpClientAdapter = _StubHttpClientAdapter((options) async {
      requestedUri = options.uri;
      if (options.uri.path.contains('/abcd/')) {
        return _jsonResponse({
          'value': [
            {
              'AccessPoint': 'tstConstructions',
              'CompanyImageUrl': 'http://122.165.40.92/img/logo.png',
              'BaseUrl': 'http://192.168.1.50/ClientAPI',
            },
          ],
          'error': {},
        });
      }
      return _jsonResponse({
        'value': [
          {
            'AccessPoint': 'defaultTenant',
            'CompanyImageUrl': '',
          },
        ],
        'error': {},
      });
    });

    final service = AccessPointService(dio: dio);

    final firstResult = await service.fetchAccessPoint('abcd');
    expect(firstResult.isSuccess, isTrue);
    expect(firstResult.accessPoint, 'tstConstructions');
    expect(firstResult.baseUrl, 'http://192.168.1.50/ClientAPI/');
    expect(AppUrls.baseUrl, 'http://192.168.1.50/ClientAPI/');
    expect(await LocalStorageService.getBaseUrl(), 'http://192.168.1.50/ClientAPI/');
    expect(
      requestedUri.toString(),
      startsWith('${AppUrls.defaultBaseUrl}api/Construction/Mobile/v1/GetaccessPoint/abcd/'),
    );

    // Switching to an Access ID whose response has no BaseUrl still calls
    // defaultBaseUrl and resets AppUrls.baseUrl cleanly to defaultBaseUrl.
    final secondResult = await service.fetchAccessPoint('legacy');
    expect(secondResult.isSuccess, isTrue);
    expect(secondResult.accessPoint, 'defaultTenant');
    expect(
      requestedUri.toString(),
      startsWith('${AppUrls.defaultBaseUrl}api/Construction/Mobile/v1/GetaccessPoint/legacy/'),
    );
    expect(AppUrls.baseUrl, AppUrls.defaultBaseUrl);
    expect(await LocalStorageService.getBaseUrl(), isNull);
  });
}
