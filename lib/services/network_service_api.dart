import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:get/get.dart';

import 'package:http/http.dart' as http;

abstract class BaseApiService {
  Future<T> get<T>(
      String url, {
        Map<String, dynamic>? params,
        String? token,
        required T Function(dynamic data) parser,
      });

  Future<T> post<T>(
      String url,
      dynamic data, {
        String? token,
        required T Function(dynamic data) parser,
      });

  Future<T> delete<T>(
      String url, {
        Map<String, dynamic>? params,
        String? token,
        required T Function(dynamic data) parser,
      });
}

class NetworkApiService extends BaseApiService {
  bool isLoggingOut = false;
  static const int _maxRetries = 3;
  static const Duration _timeout = Duration(seconds: 15);
  static const Duration _initialBackoff = Duration(milliseconds: 200);
  static bool _is401Handling = false;

  http.Client _createClient() => http.Client();

  void _handleUnauthorized() {
    if (_is401Handling) return;

    /// Prevent navigation if already in AuthBaseWidget
    if (Get.currentRoute == '/LoginScreens') return;

    _is401Handling = true;

    // Future.microtask(() async {
    //   try {
    //     final PreferenceHelper preferenceHelper = Get.find<PreferenceHelper>();
    //     if (preferenceHelper.getBool(AppConstant.isGuest)) {
    //       log("401 Unauthorized ignored for Guest user");
    //       return;
    //     }
    //     preferenceHelper.clear();
    //     Get.offAll(() => const LoginView());
    //   } catch (e) {
    //     log("401 Navigation Error: $e");
    //   } finally {
    //     Future.delayed(const Duration(seconds: 2), () {
    //       _is401Handling = false;
    //     });
    //   }
    // });
  }

  @override
  Future<T> get<T>(
      String url, {
        Map<String, dynamic>? params,
        String? token,
        required T Function(dynamic data) parser,
      }) async {
    return _request<T>(
          () async {
        final client = _createClient();
        try {
          final uri = Uri.parse(url).replace(
            queryParameters: params?.map((k, v) => MapEntry(k, v.toString())),
          );

          log('🔗 GET URL: $uri');

          return await client
              .get(uri, headers: _headers(token))
              .timeout(_timeout);
        } finally {
          client.close();
        }
      },
      url,
      params,
      parser,
    );
  }

  @override
  Future<T> post<T>(
      String url,
      dynamic data, {
        String? token,
        required T Function(dynamic data) parser,
      }) async {
    return _request<T>(
          () async {
        final client = _createClient();
        try {
          return await client
              .post(
            Uri.parse(url),
            body: jsonEncode(data),
            headers: _headers(token),
          )
              .timeout(_timeout);
        } finally {
          client.close();
        }
      },
      url,
      data,
      parser,
    );
  }

  @override
  Future<T> delete<T>(
      String url, {
        Map<String, dynamic>? params,
        String? token,
        required T Function(dynamic data) parser,
      }) async {
    return _request<T>(
          () async {
        final client = _createClient();
        try {
          final uri = Uri.parse(url).replace(
            queryParameters: params?.map((k, v) => MapEntry(k, v.toString())),
          );

          return await client
              .delete(uri, headers: _headers(token))
              .timeout(_timeout);
        } finally {
          client.close();
        }
      },
      url,
      params,
      parser,
    );
  }


  Future<T> postMultipart<T>(
      String url, {
        required Map<String, String> fields,
        File? file,
        required String fileKey,
        String? token,
        required T Function(dynamic data) parser,
      }) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(url));

      request.headers.addAll({
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      });

      request.fields.addAll(fields);

      if (file != null) {
        request.files.add(
          await http.MultipartFile.fromPath(fileKey, file.path),
        );
      }

      log("📤 Multipart URL: $url");
      log("📤 Fields: $fields");
      log("📤 File: ${file?.path}");

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      log("📥 Response: ${response.body}");

      final json = jsonDecode(response.body);
      return parser(json);
    } catch (e) {
      log("🔥 Multipart Error: $e");
      throw Exception("Something went wrong");
    }
  }

  Future<T> _request<T>(
      Future<http.Response> Function() request,
      String url,
      dynamic data,
      T Function(dynamic data) parser,
      ) async {
    int retryCount = 0;
    Duration backoff = _initialBackoff;

    while (retryCount < _maxRetries) {
      try {
        final response = await request();

        log(
          '🔹 API CALL\n'
              'URL: $url\n'
              'REQUEST: ${jsonEncode(data)}\n'
              'STATUS: ${response.statusCode}\n'
              'RESPONSE: ${response.body}',
        );

        if ((response.statusCode == 503 || response.statusCode == 429) &&
            retryCount < _maxRetries - 1) {
          await Future.delayed(backoff);
          backoff *= 2;
          retryCount++;
          continue;
        }

        if (response.statusCode == 401) {
          _handleUnauthorized();
        }

        return _handleResponse<T>(response, parser);
      } on SocketException {
        throw Exception('No internet connection');
      } on TimeoutException {
        if (retryCount < _maxRetries - 1) {
          await Future.delayed(backoff);
          backoff *= 2;
          retryCount++;
          continue;
        }
        throw Exception('Request timed out');
      } catch (e) {
        log('🔥 Error: $e');
        if (e is Exception) rethrow;
        throw Exception('Something went wrong');
      }
    }

    throw Exception('Request failed after retries');
  }

  T _handleResponse<T>(
      http.Response response,
      T Function(dynamic data) parser,
      ) {
    if (response.statusCode == 401) {
      // final PreferenceHelper preferenceHelper = Get.find<PreferenceHelper>();
      // if (!isLoggingOut && !preferenceHelper.getBool(AppConstant.isGuest)) {
      //   isLoggingOut = true;
      //
      //   log("🚨 Token expired - Logging out ONCE");
      // }

      throw Exception('Session expired');
    }
    // try {
    final json = jsonDecode(response.body);
    return parser(json);
    // } catch (e) {
    //   throw Exception('Invalid response format');
    // }
  }

  Map<String, String> _headers([String? token]) {
    final map = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    log("_headers $map");
    return map;
  }
}

