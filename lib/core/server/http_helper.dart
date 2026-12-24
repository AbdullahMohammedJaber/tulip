import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:tulip/core/local_storage/app_storage.dart';
import 'package:tulip/core/server/network.dart';
import 'package:tulip/core/server/result.dart';
import 'package:tulip/core/server/servise.dart';
import 'package:tulip/route/app_routes.dart';
import 'package:tulip/route/control_route.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'header.dart';

class HttpClient {
  static const Duration _timeout = Duration(seconds: 10);

  final http.Client _client;

  HttpClient({http.Client? client}) : _client = client ?? http.Client();

  Future<ApiResult<T>> request<T>({
    required String path,
    required String method,
    T Function(dynamic json)? converter,
    Map<String, dynamic>? queryParameters,
    dynamic data,
    Map<String, dynamic>? headers,
    bool isMultipart = false,
    File? file,
    String fileFieldName = 'file',
    bool withAuth = true,
  }) async {
    if (!await NetworkManager.hasInternetConnection()) {
      return ApiResult.noInternet(message: 'No internet connection');
    }

    final uri = _buildUri(path, queryParameters);
    final requestHeaders = _buildHeaders(headers, withAuth: withAuth);

    if (kDebugMode) {
      debugPrint('REQUEST[${method.toUpperCase()}] => $uri');
      debugPrint('Headers: ${_hideSensitiveHeaders(requestHeaders)}');
      if (queryParameters?.isNotEmpty ?? false) {
        debugPrint('Query: $queryParameters');
      }
      _debugPrintRequestBody(
        uri: uri,
        data: data,
        isMultipart: isMultipart,
        file: file,
        fileFieldName: fileFieldName,
      );
    }

    final response =
        isMultipart
            ? await _sendMultipartRequest(
              uri: uri,
              method: method,
              headers: requestHeaders,
              data: data,
              file: file,
              fileFieldName: fileFieldName,
            )
            : await _sendJsonRequest(
              uri: uri,
              method: method,
              headers: requestHeaders,
              data: data,
            );

    if (kDebugMode) {
      debugPrint('RESPONSE[${response.statusCode}] => $uri');
      debugPrint('Response: ${_responseText(response)}');
    }

    final responseData = _decodeResponse(response);

    final effectiveStatusCode =
        _extractStatusCode(responseData) ?? response.statusCode;

    if (effectiveStatusCode == 401) {
      await AppStorage.logout();
      if (withAuth) {
        ToRemoveAll(AppRoutes.login);
      }
    }

    final succeeded = _extractSucceeded(responseData);
    if (succeeded == false) {
      return ApiResult.failed(
        message: _extractMessage(responseData),
        statusCode: effectiveStatusCode,
      );
    }

    final isSuccessStatus =
        response.statusCode >= 200 && response.statusCode < 300;

    if (succeeded == true || isSuccessStatus) {
      final extractedData = _extractData(responseData);
      final result =
          converter != null
              ? converter(extractedData)
              : _castResponseData<T>(extractedData, responseData);

      return ApiResult.success(
        result,
        statusCode: effectiveStatusCode,
        message: _extractMessage(responseData),
      );
    }

    return ApiResult.failed(
      message: _extractMessage(responseData),
      statusCode: effectiveStatusCode,
    );
  }

  Uri _buildUri(String path, Map<String, dynamic>? queryParameters) {
    final uri = Uri.parse(ApiService.baseUrl).resolve(_normalizePath(path));

    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }

    return uri.replace(
      queryParameters: {
        ...uri.queryParameters,
        ...queryParameters.map((key, value) => MapEntry(key, value.toString())),
      },
    );
  }

  Map<String, String> _buildHeaders(
    Map<String, dynamic>? headers, {
    required bool withAuth,
  }) {
    return {
      ...ApiHeaders.headers(withAuth: withAuth),
      if (headers != null)
        ...headers.map((key, value) => MapEntry(key, value.toString())),
    };
  }

  void _debugPrintRequestBody({
    required Uri uri,
    required dynamic data,
    required bool isMultipart,
    required File? file,
    required String fileFieldName,
  }) {
    if (data == null && file == null) return;

    debugPrint('REQUEST BODY START => $uri');

    if (isMultipart) {
      final fields = <String, dynamic>{};
      if (data is Map) {
        data.forEach((key, value) {
          if (value != null) fields[key.toString()] = value.toString();
        });
      }
      _debugPrintLong('Multipart fields: ${_prettyJson(fields)}');
      if (file != null) {
        _debugPrintLong(
          'Multipart file: ${_prettyJson({'field': fileFieldName, 'path': file.path, 'exists': file.existsSync(), 'bytes': file.existsSync() ? file.lengthSync() : null})}',
        );
      }
    } else {
      _debugPrintLong('Body: ${data is String ? data : _prettyJson(data)}');
    }

    debugPrint('REQUEST BODY END => $uri');
  }

  String _prettyJson(dynamic value) {
    try {
      return const JsonEncoder.withIndent('  ').convert(value);
    } catch (_) {
      return value.toString();
    }
  }

  void _debugPrintLong(String text) {
    const chunkSize = 800;
    for (var i = 0; i < text.length; i += chunkSize) {
      final end = i + chunkSize > text.length ? text.length : i + chunkSize;
      debugPrint(text.substring(i, end));
    }
  }

  Future<http.Response> _sendJsonRequest({
    required Uri uri,
    required String method,
    required Map<String, String> headers,
    dynamic data,
  }) async {
    final request = http.Request(method.toUpperCase(), uri);
    request.headers.addAll(headers);

    if (data != null) {
      request.body = data is String ? data : jsonEncode(data);
    }

    final streamedResponse = await _client.send(request).timeout(_timeout);
    return http.Response.fromStream(streamedResponse);
  }

  Future<http.Response> _sendMultipartRequest({
    required Uri uri,
    required String method,
    required Map<String, String> headers,
    dynamic data,
    File? file,
    required String fileFieldName,
  }) async {
    final request = http.MultipartRequest(method.toUpperCase(), uri);
    request.headers.addAll(headers);

    if (data is Map) {
      data.forEach((key, value) {
        if (value != null) {
          request.fields[key.toString()] = value.toString();
        }
      });
    }

    if (file != null) {
      request.files.add(
        await http.MultipartFile.fromPath(fileFieldName, file.path),
      );
    }

    final streamedResponse = await _client.send(request).timeout(_timeout);
    return http.Response.fromStream(streamedResponse);
  }

  dynamic _decodeResponse(http.Response response) {
    final responseText = _responseText(response);
    if (responseText.trim().isEmpty) {
      return null;
    }

    try {
      return jsonDecode(responseText);
    } catch (_) {
      return responseText;
    }
  }

  String _responseText(http.Response response) {
    return utf8.decode(response.bodyBytes, allowMalformed: true);
  }

  String _normalizePath(String path) {
    var normalized = path.trim();
    if (normalized.startsWith('/')) {
      normalized = normalized.substring(1);
    }
    if (normalized.startsWith('api/')) {
      normalized = normalized.substring(4);
    }
    return normalized;
  }

  bool? _extractSucceeded(dynamic data) {
    if (data is Map) {
      final succeeded =
          data['success'] ?? data['succeeded'] ?? data['isSucceeded'];
      if (succeeded is bool) return succeeded;
    }
    return null;
  }

  int? _extractStatusCode(dynamic data) {
    if (data is Map) {
      final statusCode = data['httpStatusCode'] ?? data['statusCode'];
      if (statusCode is int) return statusCode;
      if (statusCode is String) return int.tryParse(statusCode);
    }
    return null;
  }

  dynamic _extractData(dynamic data) {
    if (data is Map && data.containsKey('data')) {
      return data['data'];
    }

    return data;
  }

  T _castResponseData<T>(dynamic extractedData, dynamic responseData) {
    final value = extractedData ?? responseData;
    if (value is T) return value;
    if (responseData is T) return responseData;
    return value as T;
  }

  String? _extractMessage(dynamic data) {
    if (data is String && data.trim().isNotEmpty) return data;

    if (data is Map) {
      final responseData = data['data'];
      if (responseData is String && responseData.trim().isNotEmpty) {
        return responseData;
      }

      final localizedMessage = _extractLocalizedMessage(data);
      if (localizedMessage != null) return localizedMessage;

      for (final key in ['message', 'title']) {
        final value = data[key];
        if (value is String && value.trim().isNotEmpty) return value;
      }

      final errors = data['errors'];
      if (errors is List && errors.isNotEmpty) {
        return errors.whereType<Object>().map((e) => e.toString()).join('\n');
      }
      if (errors is Map && errors.isNotEmpty) {
        return errors.values
            .expand((value) => value is List ? value : [value])
            .whereType<Object>()
            .map((e) => e.toString())
            .join('\n');
      }
    }

    return null;
  }

  String? _extractLocalizedMessage(Map data) {
    final isArabic = AppStorage.lang == 'ar';

    final primaryKeys =
        isArabic ? ['message_Ar', 'messageAr'] : ['message_En', 'messageEn'];
    final secondaryKeys =
        isArabic ? ['message_En', 'messageEn'] : ['message_Ar', 'messageAr'];

    for (final key in primaryKeys) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) return value;
    }

    for (final key in secondaryKeys) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) return value;
    }

    return null;
  }

  Map<String, dynamic> _hideSensitiveHeaders(Map<String, String> headers) {
    final sanitized = Map<String, dynamic>.from(headers);
    if (sanitized.containsKey('Authorization')) {
      sanitized['Authorization'] = 'Bearer ***';
    }
    return sanitized;
  }
}
