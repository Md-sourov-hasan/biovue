import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/models/response_data.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';

class HabitLogApiService {
  HabitLogApiService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;

  Future<void> createSleepLog({
    required Map<String, dynamic> body,
    required String logDate,
    required String userId,
  }) async {
    await _createOrUpdate(
      url: ApiEndpoints.sleepLog,
      body: body,
      logDate: logDate,
      userId: userId,
    );
  }

  Future<void> createNutritionLog({
    required Map<String, dynamic> body,
    required String logDate,
    required String userId,
  }) async {
    await _createOrUpdate(
      url: ApiEndpoints.nutritionLog,
      body: body,
      logDate: logDate,
      userId: userId,
    );
  }

  Future<void> createActivityLog({
    required Map<String, dynamic> body,
    required String logDate,
    required String userId,
  }) async {
    await _createOrUpdate(
      url: ApiEndpoints.activityLog,
      body: body,
      logDate: logDate,
      userId: userId,
    );
  }

  Future<void> createStressLog({
    required Map<String, dynamic> body,
    required String logDate,
    required String userId,
  }) async {
    await _createOrUpdate(
      url: ApiEndpoints.stressLog,
      body: body,
      logDate: logDate,
      userId: userId,
    );
  }

  Future<void> createHydrationLog({
    required Map<String, dynamic> body,
    required String logDate,
    required String userId,
  }) async {
    await _createOrUpdate(
      url: ApiEndpoints.hydrationLog,
      body: body,
      logDate: logDate,
      userId: userId,
    );
  }

  Future<void> _createOrUpdate({
    required String url,
    required Map<String, dynamic> body,
    required String logDate,
    required String userId,
  }) async {
    final int? existingId = await _findExistingLogId(
      url: url,
      logDate: logDate,
      userId: userId,
    );
    final Map<String, dynamic> requestBody = Map<String, dynamic>.from(body);
    if (existingId != null) {
      requestBody['id'] = existingId;
    }
    await _post(url, requestBody);
  }

  Future<void> _post(String url, Map<String, dynamic> body) async {
    final token = StorageService.token;
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please login again.');
    }

    final response = await _networkCaller.postRequest(
      url,
      body: body,
      token: 'Bearer $token',
    );

    if (!response.isSuccess) {
      throw Exception(
        response.errorMessage.isEmpty
            ? 'Failed to save habit log'
            : response.errorMessage,
      );
    }
  }

  Future<int?> _findExistingLogId({
    required String url,
    required String logDate,
    required String userId,
  }) async {
    final token = StorageService.token;
    if (token == null || token.isEmpty) {
      return null;
    }

    final ResponseData response = await _networkCaller.getRequest(
      url,
      token: 'Bearer $token',
      queryParams: <String, dynamic>{
        'user_id': userId,
        'log_date': logDate,
      },
    );

    if (!response.isSuccess) {
      return null;
    }

    return _extractExistingId(
      payload: response.responseData,
      userId: userId,
      logDate: logDate,
    );
  }

  int? _extractExistingId({
    required dynamic payload,
    required String userId,
    required String logDate,
  }) {
    final List<Map<String, dynamic>> candidates = _collectCandidateMaps(payload);
    for (final item in candidates) {
      final String itemUserId = (item['user_id'] ?? '').toString();
      final String itemLogDate = (item['log_date'] ?? '').toString();
      final int? id = int.tryParse((item['id'] ?? '').toString());
      if (id == null) {
        continue;
      }
      final bool userMatches = itemUserId.isEmpty || itemUserId == userId;
      final bool dateMatches =
          itemLogDate.isNotEmpty && itemLogDate.startsWith(logDate);
      if (userMatches && dateMatches) {
        return id;
      }
    }
    return null;
  }

  List<Map<String, dynamic>> _collectCandidateMaps(dynamic value) {
    if (value is List) {
      return value
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(growable: false);
    }

    final Map<String, dynamic>? map = _asMap(value);
    if (map == null) {
      return const <Map<String, dynamic>>[];
    }

    final dynamic nested = map['data'] ?? map['items'] ?? map['results'];
    if (nested is List) {
      return nested
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(growable: false);
    }

    if (nested is Map) {
      return <Map<String, dynamic>>[Map<String, dynamic>.from(nested)];
    }

    if (map.containsKey('id') && map.containsKey('log_date')) {
      return <Map<String, dynamic>>[map];
    }

    return const <Map<String, dynamic>>[];
  }

  Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map(
        (dynamic key, dynamic item) => MapEntry(key.toString(), item),
      );
    }
    return null;
  }
}
