import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';

class PlanDetails {
  PlanDetails({
    required this.id,
    required this.name,
    required this.planType,
    required this.billingCycle,
    required this.status,
    required this.price,
    this.duration,
    this.memberLimit,
    this.projectionLimit = 0,
    this.features = const <String>[],
  });

  final int id;
  final String name;
  final String planType;
  final String billingCycle;
  final int? duration;
  final int? memberLimit;
  final int projectionLimit;
  final List<String> features;
  final bool status;
  final String price;

  bool get isActive => status;
  bool get isFree => price.trim() == '0' || price.trim() == '0.00';

  factory PlanDetails.fromJson(Map<String, dynamic> json) {
    return PlanDetails(
      id: _toInt(json['id']) ?? 0,
      name: (json['name'] ?? '').toString(),
      planType: (json['plan_type'] ?? '').toString().trim().toLowerCase(),
      billingCycle:
          (json['billing_cycle'] ?? '').toString().trim().toLowerCase(),
      duration: _toInt(json['duration']),
      memberLimit: _toInt(json['member_limit']),
      projectionLimit: _toInt(json['projection_limit']) ?? 0,
      features: _toStringList(json['features']),
      status: _toBool(json['status']),
      price: (json['price'] ?? '0').toString(),
    );
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static bool _toBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is num) return value == 1;
    final String normalized = value.toString().trim().toLowerCase();
    return normalized == 'true' || normalized == '1' || normalized == 'active';
  }

  static List<String> _toStringList(dynamic value) {
    if (value is List) {
      return value.map((item) => item.toString()).toList();
    }
    return <String>[];
  }
}

class PlanService {
  PlanService({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;
  PlanDetails? _cachedPlan;

  Future<PlanDetails> fetchPlanById({
    required String planId,
    String? token,
  }) async {
    final response = await _networkCaller.getRequest(
      ApiEndpoints.individualPlan(planId),
      token: token,
    );

    if (!response.isSuccess) {
      throw Exception(
        response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Failed to load plan',
      );
    }

    final dynamic data = response.responseData;
    if (data is Map<String, dynamic>) {
      final bool success = data['success'] == true;
      final dynamic payload = data['data'];
      if (!success) {
        final dynamic message = data['message'];
        throw Exception(
          message != null && message.toString().trim().isNotEmpty
              ? message.toString()
              : 'Failed to load plan',
        );
      }
      if (payload is Map<String, dynamic>) {
        return PlanDetails.fromJson(payload);
      }
    }

    throw Exception('Unexpected response format');
  }

  Future<PlanDetails?> fetchCurrentUserPlan({
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cachedPlan != null) {
      return _cachedPlan;
    }

    final String? planId = StorageService.planId;
    if (planId == null || planId.trim().isEmpty || planId == 'null') {
      return null;
    }

    final String? token = StorageService.token;
    final String? tokenType = StorageService.tokenType;
    final String authToken = _formatAuthToken(
      token: token,
      tokenType: tokenType,
    );

    final PlanDetails plan = await fetchPlanById(
      planId: planId,
      token: authToken.isEmpty ? null : authToken,
    );
    _cachedPlan = plan;
    return plan;
  }

  void clearCachedPlan() {
    _cachedPlan = null;
  }

  String _formatAuthToken({
    required String? token,
    required String? tokenType,
  }) {
    final String trimmedToken = (token ?? '').trim();
    if (trimmedToken.isEmpty) return '';
    final String type = (tokenType ?? '').trim();
    if (type.isEmpty) return 'Bearer $trimmedToken';
    return '${type[0].toUpperCase()}${type.substring(1)} $trimmedToken';
  }
}
