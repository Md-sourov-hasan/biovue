import 'package:get/get.dart';

import 'package:biovue/core/common/controllers/professional_plan_access_controller.dart';
import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/models/response_data.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/core/utils/logging/logger.dart';
import 'package:biovue/routes/app_routes.dart';

class SettingsController extends GetxController {
  final RxString subscriptionBillingSummary =
      'Manage your plan, billing, and access'.obs;
  final RxString trainerName = 'Coach Sarah Miller'.obs;
  final RxString trainerEmail = 'sarah.miller@biovue.fit'.obs;
  final RxString trainerImageUrl = ''.obs;
  final RxString trainerAge = ''.obs;
  final RxString trainerSex = ''.obs;
  final RxString trainerHeight = ''.obs;
  final RxString trainerWeight = ''.obs;
  final RxString trainerLocation = ''.obs;
  final RxString trainerBio = ''.obs;
  final RxString trainerExperienceYears = ''.obs;
  final RxList<String> trainerSpecialties = <String>[].obs;
  final RxList<String> trainerServices = <String>[].obs;
  final RxnInt trainerProfileId = RxnInt();
  final RxBool isLoadingProfile = false.obs;
  final RxBool hasLoadedProfile = false.obs;
  final RxString timeZone = 'Pacific Time (PT) - Los Angeles'.obs;
  final RxString quietStart = '8:00 AM'.obs;
  final RxString quietEnd = '6:00 PM'.obs;

  final RxBool notifyNewMessages = true.obs;
  final RxBool notifyMissedCheckins = true.obs;
  final RxBool notifyProgramMilestones = true.obs;
  final RxBool notifyAiInsights = true.obs;
  final RxBool notifyWeeklySummary = true.obs;

  final RxBool autoRemindMissed = true.obs;
  final RxBool allowBulkReminders = true.obs;
  final RxString defaultReminderTime = 'Morning (09:00 AM)'.obs;

  final RxBool showProgramGoals = true.obs;
  final RxBool showWellnessTargets = true.obs;
  final RxBool showSupplements = true.obs;
  final RxBool showProgressGraphs = true.obs;
  final RxBool showAiInsights = true.obs;

  final RxBool enableSendMotivation = true.obs;
  final RxBool allowScheduledMessages = true.obs;

  final RxSet<String> deliveryMethods = <String>{'In-app Message'}.obs;

  final RxBool isSaving = false.obs;
  final RxBool isLoadingSettings = false.obs;
  final RxBool hasLoadedNotificationSettings = false.obs;
  final RxnInt notificationSettingsId = RxnInt();

  static const List<String> deliveryOptions = [
    'In-app Message',
    'Push Notification',
  ];

  void toggleDeliveryMethod(String value) {
    if (deliveryMethods.contains(value)) {
      deliveryMethods.remove(value);
    } else {
      deliveryMethods.add(value);
    }
  }

  String get subscriptionBillingTitle => 'Subscription & Billing';

  String get subscriptionBillingSubtitle => subscriptionBillingSummary.value;

  Future<void> openSubscriptionBilling() async {
    final dynamic result = await Get.toNamed(
      AppRoute.getTrainerSubscriptionBilling(),
    );
    await ProfessionalPlanAccessController.ensureRegistered().refresh(
      force: true,
    );
    _syncSubscriptionBillingSummary();
    if (result == true) {
      subscriptionBillingSummary.refresh();
    }
  }

  @override
  void onInit() {
    super.onInit();
    _syncSubscriptionBillingSummary();
    loadMyProfile();
    loadNotificationSettings();
  }

  void _syncSubscriptionBillingSummary() {
    final String planName = (StorageService.planName ?? '').trim();
    final int planDuration = StorageService.planDuration;

    if (planName.isEmpty || planName == 'null') {
      subscriptionBillingSummary.value =
          'Manage your plan, billing, and access';
      return;
    }

    String cycleLabel = 'Active plan';
    if (planDuration >= 365) {
      cycleLabel = 'Annual plan';
    } else if (planDuration >= 180) {
      cycleLabel = '6 month plan';
    } else if (planDuration >= 28) {
      cycleLabel = 'Monthly plan';
    } else if (planDuration > 0) {
      cycleLabel = '$planDuration day plan';
    }

    subscriptionBillingSummary.value = '$planName • $cycleLabel';
  }

  bool get isInitialLoading {
    final bool profileLoaded = hasLoadedProfile.value;
    final bool settingsLoaded = hasLoadedNotificationSettings.value;
    return !profileLoaded || !settingsLoaded;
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

  String _normalizeReminderTime(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) return trimmed;

    final match = RegExp(
      r'(\d{1,2}:\d{2}\s?(AM|PM))',
      caseSensitive: false,
    ).firstMatch(trimmed);
    if (match != null) {
      return match.group(1)!.replaceAll(RegExp(r'\s+'), ' ').toUpperCase();
    }

    final parenMatch = RegExp(r'\(([^)]+)\)').firstMatch(trimmed);
    if (parenMatch != null) {
      final String inside = (parenMatch.group(1) ?? '').trim();
      if (inside.isNotEmpty) return inside;
    }

    return trimmed;
  }

  Future<void> loadMyProfile() async {
    final String userId = (StorageService.userId ?? '').trim();
    final String? token = _authorizationToken;
    if (userId.isEmpty || token == null) {
      hasLoadedProfile.value = true;
      return;
    }

    hasLoadedProfile.value = false;
    isLoadingProfile.value = true;
    try {
      final ResponseData response = await NetworkCaller().getRequest(
        ApiEndpoints.getMyProfile(userId),
        token: token,
      );

      if (!response.isSuccess) {
        AppLoggerHelper.debug(
          'Settings profile load failed: ${response.errorMessage}',
        );
        return;
      }

      final Map<String, dynamic>? root =
          _asStringKeyedMap(response.responseData);
      final Map<String, dynamic>? data =
          _asStringKeyedMap(root?['data'] ?? root);
      if (data == null) {
        return;
      }

      trainerName.value = _asString(data['name'], fallback: trainerName.value);
      trainerEmail.value =
          _asString(data['email'], fallback: trainerEmail.value);

      final Map<String, dynamic>? profile = _asStringKeyedMap(data['profile']);
      if (profile == null) {
        trainerImageUrl.value = _firstNonEmptyString(<dynamic>[
          data['image_url'],
          trainerImageUrl.value,
        ]);
        return;
      }

      trainerProfileId.value = _toInt(profile['id']);
      trainerImageUrl.value = _firstNonEmptyString(<dynamic>[
        profile['image'],
        profile['current_image'],
        data['image_url'],
      ]);
      trainerAge.value = _asString(profile['age']);
      trainerSex.value = _asString(profile['sex']);
      trainerHeight.value = _asString(profile['height']);
      trainerWeight.value = _asString(profile['weight']);
      trainerLocation.value = _asString(profile['location']);
      trainerBio.value = _asString(profile['bio']);
      trainerExperienceYears.value = _asString(profile['experience_years']);
      trainerSpecialties.assignAll(_stringList(profile['specialties']));
      trainerServices.assignAll(_stringList(profile['services']));
    } catch (e) {
      AppLoggerHelper.error('Settings profile load failed', e);
    } finally {
      isLoadingProfile.value = false;
      hasLoadedProfile.value = true;
    }
  }

  Future<void> loadNotificationSettings() async {
    final String? token = _authorizationToken;
    if (token == null) {
      hasLoadedNotificationSettings.value = true;
      return;
    }

    hasLoadedNotificationSettings.value = false;
    isLoadingSettings.value = true;
    try {
      final ResponseData response = await NetworkCaller().getRequest(
        ApiEndpoints.getSettings,
        token: token,
      );

      if (!response.isSuccess) {
        AppLoggerHelper.debug(
          'Settings GET failed: ${response.errorMessage}',
        );
        return;
      }

      final Map<String, dynamic>? root =
          _asStringKeyedMap(response.responseData);
      final Map<String, dynamic>? data =
          _asStringKeyedMap(root?['data'] ?? root);
      if (data == null) {
        return;
      }

      notificationSettingsId.value = _toInt(data['id']);
      notifyNewMessages.value = _asBoolFlag(
        data['coach_messages'] ?? data['client_messages'],
      );
      notifyMissedCheckins.value = _asBoolFlag(data['missed_checkin_alerts']);
      notifyProgramMilestones.value = _asBoolFlag(
          data['program_milestone_updates'] ?? data['goal_updates']);
      notifyAiInsights.value = _asBoolFlag(data['ai_insights']);
      notifyWeeklySummary.value = _asBoolFlag(data['weekly_summary_email']);
      autoRemindMissed.value = _asBoolFlag(data['auto_remind_missed_checkins']);
      allowBulkReminders.value = _asBoolFlag(data['check_in_reminder_alerts']);

      final String reminderTime = _asString(data['default_reminder_time']);
      if (reminderTime.isNotEmpty) {
        defaultReminderTime.value = reminderTime;
      }
    } catch (e) {
      AppLoggerHelper.error('Settings GET failed', e);
    } finally {
      isLoadingSettings.value = false;
      hasLoadedNotificationSettings.value = true;
    }
  }

  Map<String, dynamic> buildPostBody() {
    return <String, dynamic>{
      'coach_messages': notifyNewMessages.value ? 1 : 0,
      'client_messages': notifyNewMessages.value ? 1 : 0,
      'missed_checkin_alerts': notifyMissedCheckins.value ? 1 : 0,
      'program_milestone_updates': notifyProgramMilestones.value ? 1 : 0,
      'ai_insights': notifyAiInsights.value ? 1 : 0,
      'weekly_summary_email': notifyWeeklySummary.value ? 1 : 0,
      'auto_remind_missed_checkins': autoRemindMissed.value ? 1 : 0,
      'check_in_reminder_alerts': allowBulkReminders.value ? 1 : 0,
      'default_reminder_time': _normalizeReminderTime(
        defaultReminderTime.value,
      ),
    };
  }

  Future<ResponseData> postSettings({NetworkCaller? networkCaller}) async {
    isSaving.value = true;
    try {
      final Map<String, dynamic> requestBody = buildPostBody();
      AppLoggerHelper.debug(
        'Settings POST url: ${ApiEndpoints.postSettings}',
      );
      AppLoggerHelper.debug('Settings POST body: $requestBody');
      AppLoggerHelper.debug(
        'Settings token available: ${_authorizationToken != null}',
      );

      final response = await (networkCaller ?? NetworkCaller()).postRequest(
        ApiEndpoints.postSettings,
        token: _authorizationToken,
        body: requestBody,
      );

      AppLoggerHelper.debug(
        'Settings POST response body: ${response.responseData}',
      );
      return response;
    } catch (e) {
      AppLoggerHelper.error('Settings POST failed', e);
      return ResponseData(
        isSuccess: false,
        statusCode: 0,
        responseData: null,
        errorMessage: 'Update failed',
      );
    } finally {
      isSaving.value = false;
    }
  }

  String _asString(dynamic value, {String fallback = ''}) {
    final String text = (value ?? '').toString().trim();
    return text.isEmpty ? fallback : text;
  }

  String _firstNonEmptyString(List<dynamic> values) {
    for (final dynamic value in values) {
      final String text = (value ?? '').toString().trim();
      if (text.isNotEmpty && text.toLowerCase() != 'null') {
        return text;
      }
    }
    return '';
  }

  List<String> _stringList(dynamic value) {
    if (value is! List) {
      return const <String>[];
    }

    return value
        .map((dynamic item) => item.toString().trim())
        .where((String item) => item.isNotEmpty && item.toLowerCase() != 'null')
        .toList();
  }

  int? _toInt(dynamic value) {
    return int.tryParse((value ?? '').toString().trim());
  }

  bool _asBoolFlag(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value == 1;

    final String normalized = (value ?? '').toString().trim().toLowerCase();
    return normalized == '1' ||
        normalized == 'true' ||
        normalized == 'yes' ||
        normalized == 'success';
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
}
