import 'dart:convert';

import 'package:biovue/core/core.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/ai_observed_metrics_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/view_all_clients_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/services/ai_observed_metrics_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class NeedAttentionClientController extends GetxController {
  NeedAttentionClientController({
    AiObservedMetricsService? aiObservedMetricsService,
  }) : _aiObservedMetricsService =
            aiObservedMetricsService ?? AiObservedMetricsService();

  final AiObservedMetricsService _aiObservedMetricsService;

  final RxList<AiObservedMetricModel> observedMetrics =
      <AiObservedMetricModel>[].obs;
  final RxBool isLoadingObservedMetrics = false.obs;
  final RxString observedMetricsError = ''.obs;
  final RxInt userId = 0.obs;

  final RxString programName = ''.obs;
  final RxString duration = ''.obs;
  final RxString primaryGoal = ''.obs;
  final RxString intensity = ''.obs;
  final RxBool isLoadingProgramContext = false.obs;
  final RxString programContextError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final dynamic argument = Get.arguments;
    if (argument is ClientModel && argument.id > 0) {
      userId.value = argument.id;
    }
    fetchAiObservedMetrics();
    if (userId.value > 0) {
      fetchProgramContext();
    }
  }

  Future<void> fetchAiObservedMetrics() async {
    if (isLoadingObservedMetrics.value) {
      return;
    }

    isLoadingObservedMetrics.value = true;
    observedMetricsError.value = '';

    try {
      final response = await _aiObservedMetricsService.fetchAiObservedMetrics();
      observedMetrics.assignAll(response.items);
      debugPrint('✓ AI observed metrics fetched: ${response.items.length} items');
    } catch (e) {
      observedMetricsError.value = _normalizeErrorMessage(e);
      debugPrint('✗ AI observed metrics fetch failed');
      debugPrint('error: ${observedMetricsError.value}');
      debugPrint('raw error: $e');
    } finally {
      isLoadingObservedMetrics.value = false;
    }
  }

  void bindClient(ClientModel client) {
    if (client.id <= 0) {
      return;
    }
    if (userId.value == client.id) {
      return;
    }
    userId.value = client.id;
    fetchProgramContext();
  }

  String? get _authorizationToken {
    final String? token = StorageService.token;
    if (token == null || token.isEmpty) {
      return null;
    }

    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    if (tokenType.isEmpty) {
      return 'Bearer $token';
    }

    return '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';
  }

  Future<void> fetchProgramContext() async {
    if (userId.value <= 0 || isLoadingProgramContext.value) {
      return;
    }

    isLoadingProgramContext.value = true;
    programContextError.value = '';

    try {
      final Uri uri = Uri.parse(ApiEndpoints.adjustProgramById(userId.value));
      debugPrint('Adjust program context fetch start: url=$uri');
      final response = await http.get(uri, headers: {
        'Authorization': _authorizationToken ?? '',
      });

      debugPrint('Adjust program context status: ${response.statusCode}');
      debugPrint('Adjust program context body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> decoded =
            jsonDecode(response.body) as Map<String, dynamic>;
        final dynamic rawData = decoded['data'];
        final Map<String, dynamic> payload =
            rawData is Map<String, dynamic> ? rawData : decoded;

        programName.value =
            (payload['program_name'] ?? '').toString().trim();
        duration.value = (payload['duration'] ?? '').toString().trim();
        primaryGoal.value =
            (payload['primary_goal'] ?? '').toString().trim();
        intensity.value = (payload['intensity'] ?? '').toString().trim();
      } else {
        programContextError.value =
            'Failed to fetch program context (${response.statusCode}).';
      }
    } catch (e) {
      programContextError.value = _normalizeErrorMessage(e);
      debugPrint('Adjust program context fetch error: $e');
    } finally {
      isLoadingProgramContext.value = false;
    }
  }

  String _normalizeErrorMessage(Object error) {
    final String raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw;
  }
}
