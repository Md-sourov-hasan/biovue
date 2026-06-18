import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart';
import 'package:http/http.dart' as http;

import '../models/response_data.dart';
import '../utils/logging/logger.dart';

class NetworkCaller {
  final int timeoutDuration = 30;
  static const int _responseLogPreviewLimit = 240;

  Future<ResponseData> getRequest(
    String url, {
    String? token,
    Map<String, String>? headers,
    Map<String, dynamic>? queryParams,
    int? timeoutSeconds,
  }) async {
    Uri uri = Uri.parse(url);
    if (queryParams != null) {
      uri = uri.replace(
        queryParameters: queryParams.map((k, v) => MapEntry(k, v.toString())),
      );
    }

    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': token,
      if (headers != null) ...headers,
    };

    try {
      final response = await get(
        uri,
        headers: requestHeaders,
      ).timeout(Duration(seconds: timeoutSeconds ?? timeoutDuration));
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<ResponseData> postRequest(
    String url, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? headers,
    int? timeoutSeconds,
    bool sendBodyWhenNull = true,
  }) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': token,
      if (headers != null) ...headers,
    };

    try {
      final response = await post(
        Uri.parse(url),
        headers: requestHeaders,
        body: body == null && !sendBodyWhenNull ? null : jsonEncode(body ?? {}),
      ).timeout(Duration(seconds: timeoutSeconds ?? timeoutDuration));
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<ResponseData> putRequest(
    String url, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? headers,
  }) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': token,
      if (headers != null) ...headers,
    };

    try {
      final response = await put(
        Uri.parse(url),
        headers: requestHeaders,
        body: jsonEncode(body ?? {}),
      ).timeout(Duration(seconds: timeoutDuration));
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<ResponseData> patchRequest(
    String url, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? headers,
  }) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': token,
      if (headers != null) ...headers,
    };

    try {
      final response = await patch(
        Uri.parse(url),
        headers: requestHeaders,
        body: jsonEncode(body ?? {}),
      ).timeout(Duration(seconds: timeoutDuration));
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<ResponseData> deleteRequest(
    String url, {
    String? token,
    Map<String, String>? headers,
  }) async {
    Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': token,
      if (headers != null) ...headers,
    };

    try {
      final response = await delete(
        Uri.parse(url),
        headers: requestHeaders,
      ).timeout(Duration(seconds: timeoutDuration));
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  Future<ResponseData> multipartRequest(
    String url, {
    required String method, // "POST", "PATCH", "PUT"
    Map<String, String>? fields,
    Map<String, String>? headers,
    List<http.MultipartFile>? files,
    String? token,
    int? timeoutSeconds,
  }) async {
    Uri uri = Uri.parse(url);
    Map<String, String> requestHeaders = {
      'Accept': 'application/json',
      if (token != null) 'Authorization': token,
      if (headers != null) ...headers,
    };

    try {
      var request = http.MultipartRequest(method.toUpperCase(), uri);
      request.headers.addAll(requestHeaders);

      if (fields != null) request.fields.addAll(fields);
      if (files != null) request.files.addAll(files);

      final streamedResponse = await request
          .send()
          .timeout(Duration(seconds: timeoutSeconds ?? timeoutDuration));
      final response = await Response.fromStream(streamedResponse);

      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  ResponseData _handleResponse(Response response) {
    _logResponse(response);
    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      decoded = response.body;
    }
    final bool isHtmlError =
        response.statusCode >= 400 && _looksLikeHtml(decoded);
    final Map<String, dynamic>? decodedMap = _asStringKeyedMap(decoded);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return ResponseData(
        isSuccess: true,
        statusCode: response.statusCode,
        responseData: decoded,
        errorMessage: '',
      );
    } else if (response.statusCode == 400) {
      return ResponseData(
        isSuccess: false,
        statusCode: response.statusCode,
        responseData: decoded,
        errorMessage: _extractErrorMessages(
          decodedMap?['errorSources'] ??
              decodedMap?['errors'] ??
              decodedMap?['message'] ??
              decoded,
        ),
      );
    } else if (response.statusCode == 401) {
      return ResponseData(
        isSuccess: false,
        statusCode: 401,
        responseData: decoded,
        errorMessage: _extractTopLevelMessage(
          decoded,
          fallback: 'Unauthorized request',
        ),
      );
    } else if (response.statusCode == 403) {
      return ResponseData(
        isSuccess: false,
        statusCode: 403,
        responseData: decoded,
        errorMessage: _extractTopLevelMessage(
          isHtmlError ? null : decoded,
          fallback: 'You do not have permission to do that right now.',
        ),
      );
    } else if (response.statusCode == 502 ||
        response.statusCode == 503 ||
        response.statusCode == 504) {
      return ResponseData(
        isSuccess: false,
        statusCode: response.statusCode,
        responseData: decoded,
        errorMessage: 'Service unavailable. Please try again in a few minutes.',
      );
    } else if (response.statusCode == 500) {
      return ResponseData(
        isSuccess: false,
        statusCode: 500,
        responseData: decoded,
        errorMessage: _extractTopLevelMessage(
          decoded,
          fallback: 'Server error occurred',
        ),
      );
    } else {
      return ResponseData(
        isSuccess: false,
        statusCode: response.statusCode,
        responseData: decoded,
        errorMessage: _extractTopLevelMessage(
          isHtmlError ? null : decoded,
          fallback: 'Unknown error occurred',
        ),
      );
    }
  }

  void _logResponse(Response response) {
    AppLoggerHelper.debug('Status: ${response.statusCode}');

    final String rawBody = response.body;
    if (rawBody.isEmpty) {
      AppLoggerHelper.debug('Body: <empty>');
      return;
    }

    final String compactBody = rawBody.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        compactBody.length > _responseLogPreviewLimit) {
      AppLoggerHelper.debug(
        'Body: [success response omitted, ${compactBody.length} chars]',
      );
      return;
    }

    if (compactBody.length <= _responseLogPreviewLimit) {
      AppLoggerHelper.debug('Body: $compactBody');
      return;
    }

    final String preview = compactBody.substring(0, _responseLogPreviewLimit);
    final int remainingLength = compactBody.length - _responseLogPreviewLimit;
    AppLoggerHelper.debug(
      'Body: $preview... [truncated $remainingLength chars]',
    );
  }

  Map<String, dynamic>? _asStringKeyedMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map(
        (dynamic key, dynamic mapValue) => MapEntry(key.toString(), mapValue),
      );
    }
    return null;
  }

  String _extractTopLevelMessage(dynamic decoded, {required String fallback}) {
    if (decoded == null) {
      return fallback;
    }
    final Map<String, dynamic>? decodedMap = _asStringKeyedMap(decoded);
    final dynamic message = decodedMap != null
        ? decodedMap['message'] ?? decodedMap['error'] ?? decodedMap['detail']
        : decoded;

    if (message == null) {
      return fallback;
    }

    final String text = message.toString().trim();
    return text.isNotEmpty && text != 'null' ? text : fallback;
  }

  bool _looksLikeHtml(dynamic decoded) {
    if (decoded is String) {
      final String lower = decoded.toLowerCase();
      return lower.contains('<!doctype html') || lower.contains('<html');
    }
    return false;
  }

  String _extractErrorMessages(dynamic errorSources) {
    if (errorSources is List) {
      final List<String> messages = errorSources
          .map(_extractSingleErrorMessage)
          .where((message) => message.isNotEmpty)
          .toList();
      if (messages.isNotEmpty) {
        return messages.join(', ');
      }
    }

    final Map<String, dynamic>? sourceMap = _asStringKeyedMap(errorSources);
    if (sourceMap != null && sourceMap.isNotEmpty) {
      final List<String> messages = <String>[];
      for (final dynamic value in sourceMap.values) {
        if (value is List) {
          for (final dynamic item in value) {
            final String message = _extractSingleErrorMessage(item);
            if (message.isNotEmpty) {
              messages.add(message);
            }
          }
          continue;
        }
        final String message = _extractSingleErrorMessage(value);
        if (message.isNotEmpty) {
          messages.add(message);
        }
      }
      if (messages.isNotEmpty) {
        return messages.join(', ');
      }
    }

    final String fallbackMessage = _extractSingleErrorMessage(errorSources);
    if (fallbackMessage.isNotEmpty) {
      return fallbackMessage;
    }
    return 'Validation error';
  }

  String _extractSingleErrorMessage(dynamic errorSource) {
    final Map<String, dynamic>? errorMap = _asStringKeyedMap(errorSource);
    if (errorMap != null) {
      final dynamic mappedMessage =
          errorMap['message'] ?? errorMap['error'] ?? errorMap['detail'];
      if (mappedMessage != null) {
        final String text = mappedMessage.toString().trim();
        if (text.isNotEmpty && text != 'null') {
          return text;
        }
      }
    }

    if (errorSource != null) {
      final String text = errorSource.toString().trim();
      if (text.isNotEmpty && text != 'null') {
        return text;
      }
    }
    return '';
  }

  ResponseData _handleError(dynamic error) {
    AppLoggerHelper.error('Request error', error);
    if (error is TimeoutException) {
      return ResponseData(
        isSuccess: false,
        statusCode: 408,
        responseData: '',
        errorMessage: 'Request timeout',
      );
    }
    return ResponseData(
      isSuccess: false,
      statusCode: 500,
      responseData: '',
      errorMessage: error.toString(),
    );
  }
}
