import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/common/controllers/measurement_system_controller.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/User/presentation/settings/models/user_settings_models.dart';
import 'package:biovue/features/User/presentation/settings/services/user_settings_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class UserSettingsController extends GetxController {
  static const String profileInfoMessage =
      'This information helps personalize your wellness insights and projections. Your privacy is our priority.';
  static const String notificationsHint =
      'Choose what you want to be notified about. You can change these settings at any time.';
  static const String deviceSyncHint =
      'Automatically synced data will appear in your dashboard and habits to provide more accurate wellness insights.';
  static const String storageSecurityLabel =
      'END-TO-END ENCRYPTED • HIPAA COMPLIANT\nSTORAGE';

  final List<String> inputPreferences = const ['Automatic', 'Manual Entry'];
  final List<String> unitSystems = const ['Metric', 'Imperial'];
  final List<String> activityLevels = const ['Low', 'Moderate', 'High'];
  final List<String> billingCycles = const ['Monthly', 'Annual'];
  final List<String> genderOptions = const ['Male', 'Female', 'Other'];

  final RxBool isSavingProfile = false.obs;
  final RxBool isLoadingProfile = false.obs;
  final RxBool hasResolvedProfile = false.obs;
  final RxBool isLoadingNotificationSettings = false.obs;
  final RxBool isSavingNotificationSettings = false.obs;
  final RxBool hasLoadedNotificationSettings = false.obs;
  final RxBool hasPendingNotificationChanges = false.obs;
  final RxnString selectedImagePath = RxnString();
  final ImagePicker _picker = ImagePicker();
  final NetworkCaller _networkCaller = NetworkCaller();
  final MeasurementSystemController _measurementController =
      MeasurementSystemController.ensureRegistered();
  final RxnInt notificationSettingsId = RxnInt();

  final RxBool _coachMessagesEnabled = false.obs;
  final RxBool _goalUpdatesEnabled = false.obs;
  final RxBool _checkInReminderEnabled = false.obs;
  final RxBool _aiInsightsEnabled = false.obs;
  final RxBool _subscriptionUpdatesEnabled = false.obs;

  @override
  void onInit() {
    super.onInit();
    personalDetail.value = personalDetail.value.copyWith(
      unitSystem: _measurementController.currentSystem,
    );
    fetchProfile();
    loadNotificationSettings();
  }

  Future<void> pickImage() async {
    final ImageSource? source = await Get.bottomSheet<ImageSource>(
      backgroundColor: Colors.white,
      SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Gallery'),
              onTap: () => Get.back(result: ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Camera'),
              onTap: () => Get.back(result: ImageSource.camera),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final XFile? image = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1000,
    );

    if (image == null) return;
    selectedImagePath.value = image.path;
  }

  Future<void> fetchProfile() async {
    hasResolvedProfile.value = false;
    isLoadingProfile.value = true;
    try {
      final profile = await UserSettingsService.fetchProfile();
      if (profile != null) {
        final String resolvedUnit = profile.unitSystem.trim().isEmpty
            ? _measurementController.currentSystem
            : profile.unitSystem.trim();
        personalDetail.value = profile.copyWith(unitSystem: resolvedUnit);
        await _measurementController.setSystem(resolvedUnit);
        debugPrint('User info: ${profile.debugSummary}');
      } else {
        debugPrint('User info: profile is null');
      }
    } catch (e) {
      debugPrint('Error fetching user info: $e');
    } finally {
      isLoadingProfile.value = false;
      hasResolvedProfile.value = true;
    }
  }

  final RxList<SettingsAccountItem> accountItems = <SettingsAccountItem>[
    const SettingsAccountItem(
      title: 'Profile Information',
      subtitle: 'Name, age, height, and health markers',
      icon: Icons.person_outline,
    ),
    const SettingsAccountItem(
      title: 'Subscription & Billing',
      subtitle: 'Premium features (Plus) (Mar 15, Next bill)',
      icon: Icons.credit_card_outlined,
    ),
  ].obs;

  final RxInt selectedInputPreference = 0.obs;

  final RxList<SettingsDeviceItem> connectedDevices = <SettingsDeviceItem>[
    const SettingsDeviceItem(
      name: 'Fitbit Charge 5',
      subtitle: 'Connected • Synced 10s ago',
      isConnected: true,
    ),
    const SettingsDeviceItem(
      name: 'Google Fit',
      subtitle: 'Connect your Android health metrics',
      isConnected: false,
    ),
    const SettingsDeviceItem(
      name: 'My FitnessPal',
      subtitle: 'Sync calorie intake and nutrition data',
      isConnected: false,
    ),
  ].obs;

  final RxList<SettingsNotificationItem> notifications =
      <SettingsNotificationItem>[].obs;

  final RxList<SettingsSecurityAction> securityActions =
      <SettingsSecurityAction>[
    const SettingsSecurityAction(
      title: 'Data visibility',
      subtitle:
          'All of your health data is private by default. It\'s only shared with connected professionals you have explicitly authorized.',
      trailingLabel: '',
      icon: LucideIcons.eye,
    ),
    // const SettingsSecurityAction(
    //   title: 'Download your data',
    //   subtitle: 'Get a copy of your health record in CSV format',
    //   trailingLabel: 'Export',
    //   icon: LucideIcons.downloadCloud,
    // ),
    // const SettingsSecurityAction(
    //   title: 'Delete account',
    //   subtitle: 'Permanently remove your account\n and all associated data',
    //   trailingLabel: 'SignOut',
    //   icon: Iconsax.profile_delete,
    //   isDanger: true,
    // ),
  ].obs;

  final Rx<UserPersonalDetail> personalDetail = const UserPersonalDetail(
    fullName: '',
    age: '',
    gender: '',
    heightCm: '',
    weightKg: '',
    activityLevel: 'Moderate',
    primaryGoal: '',
    unitSystem: 'Imperial',
  ).obs;

  final RxList<SubscriptionPlan> subscriptionPlans = <SubscriptionPlan>[
    const SubscriptionPlan(
      name: 'Free',
      subtitle: '3 Projection / month',
      price: '\$0',
      period: '/yr',
      trailingNote: 'No coach access',
      isSelected: false,
    ),
    const SubscriptionPlan(
      name: 'Plus',
      subtitle: '10 Projection / month',
      price: '\$99',
      period: '/yr',
      trailingNote: 'Limited messaging',
      isSelected: false,
    ),
    const SubscriptionPlan(
      name: 'Premium',
      subtitle: 'Unlimited Projection',
      price: '\$199',
      period: '/yr',
      trailingNote: 'Full Coach Access',
      benefits: ['Everything in Plus', 'Everything in Plus'],
      isSelected: true,
    ),
  ].obs;

  final Rx<CurrentSubscriptionSummary> currentSubscriptionSummary =
      const CurrentSubscriptionSummary(
    currentPlanLabel: 'Current Plan',
    billingLabel: 'Monthly Billing',
    planName: 'Premium',
    statusLabel: '• Active',
    nextBillingLabel: 'Next Billing: Mar 15, 2024',
    cancelLabel: 'CANCEL SUBSCRIPTION',
  ).obs;

  final RxString selectedBillingCycle = 'Monthly'.obs;

  void setInputPreference(int index) {
    selectedInputPreference.value = index;
  }

  void toggleNotification(int index, bool value) {
    if (index < 0 || index >= notifications.length) {
      return;
    }
    if (isSavingNotificationSettings.value) {
      return;
    }

    final current = notifications[index];
    if (current.enabled == value) {
      return;
    }

    notifications[index] = current.copyWith(enabled: value);
    notifications.refresh();
    _applyNotificationSelection(index, value);
    hasPendingNotificationChanges.value = true;
  }

  void toggleDeviceConnection(int index) {
    final current = connectedDevices[index];
    connectedDevices[index] = SettingsDeviceItem(
      name: current.name,
      subtitle: current.isConnected
          ? 'Connect ${current.name} to sync data'
          : 'Connected • Synced 10s ago',
      isConnected: !current.isConnected,
    );
  }

  void setUnitSystem(String unit) {
    final String normalizedUnit = unit.trim();
    final String currentUnit = personalDetail.value.unitSystem.trim();

    if (currentUnit.toLowerCase() == normalizedUnit.toLowerCase()) {
      _measurementController.setSystem(normalizedUnit);
      return;
    }

    _measurementController.setSystem(normalizedUnit);
    personalDetail.value = personalDetail.value.copyWith(
      unitSystem: normalizedUnit,
    );
  }

  void setActivityLevel(String level) {
    personalDetail.value = personalDetail.value.copyWith(activityLevel: level);
  }

  void setGender(String gender) {
    personalDetail.value = personalDetail.value.copyWith(gender: gender);
  }

  Future<void> loadNotificationSettings() async {
    final String? token = _authorizationToken;
    isLoadingNotificationSettings.value = true;
    try {
      if (token == null) {
        _syncNotifications();
        return;
      }

      final response = await _networkCaller.getRequest(
        ApiEndpoints.getSettings,
        token: token,
      );

      if (!response.isSuccess) {
        debugPrint(
          'loadNotificationSettings failed: ${response.errorMessage}',
        );
        _syncNotifications();
        return;
      }

      final Map<String, dynamic>? root = _asStringMap(response.responseData);
      final Map<String, dynamic>? data = _asStringMap(root?['data'] ?? root);
      if (data == null) {
        _syncNotifications();
        return;
      }

      _applyNotificationPayload(data);
      hasPendingNotificationChanges.value = false;
    } catch (e) {
      debugPrint('loadNotificationSettings error: $e');
      _syncNotifications();
    } finally {
      hasLoadedNotificationSettings.value = true;
      isLoadingNotificationSettings.value = false;
    }
  }

  Future<bool> saveNotificationSettings({bool showFeedback = false}) async {
    final String? token = _authorizationToken;
    if (token == null) {
      if (showFeedback) {
        _showSettingsMessage(
          'We could not verify your account right now.',
          isError: true,
        );
      }
      return false;
    }

    if (!hasPendingNotificationChanges.value) {
      if (showFeedback) {
        _showSettingsMessage('There are no changes to save.', isError: false);
      }
      return false;
    }

    isSavingNotificationSettings.value = true;
    try {
      final response = await _networkCaller.postRequest(
        ApiEndpoints.postSettings,
        token: token,
        body: buildNotificationRequestBody(),
      );

      if (!response.isSuccess) {
        debugPrint(
          'saveNotificationSettings failed: ${response.errorMessage}',
        );
        if (showFeedback) {
          _showSettingsMessage(
            'We could not update your notification settings.',
            isError: true,
          );
        }
        return false;
      }

      final Map<String, dynamic>? root = _asStringMap(response.responseData);
      final Map<String, dynamic>? data = _asStringMap(root?['data'] ?? root);
      if (data != null) {
        _applyNotificationPayload(data);
      } else {
        _syncNotifications();
      }
      hasPendingNotificationChanges.value = false;
      if (showFeedback) {
        _showSettingsMessage(
          'Your notification settings have been updated.',
          isError: false,
        );
      }
      return true;
    } catch (e) {
      debugPrint('saveNotificationSettings error: $e');
      if (showFeedback) {
        _showSettingsMessage(
          'We could not update your notification settings.',
          isError: true,
        );
      }
      return false;
    } finally {
      isSavingNotificationSettings.value = false;
    }
  }

  Map<String, dynamic> buildNotificationRequestBody() {
    return <String, dynamic>{
      'coach_messages': _coachMessagesEnabled.value ? 1 : 0,
      'goal_updates': _goalUpdatesEnabled.value ? 1 : 0,
      'auto_remind_missed_checkins': _checkInReminderEnabled.value ? 1 : 0,
      'ai_insights': _aiInsightsEnabled.value ? 1 : 0,
      'subscription_updates': _subscriptionUpdatesEnabled.value ? 1 : 0,
    };
  }

  Future<bool> saveProfile({
    required String fullName,
    required String age,
    required String gender,
    required String heightCm,
    required String weightKg,
    required String primaryGoal,
    required String activityLevel,
    required String unitSystem,
    String? bodyFat,
    String? location,
    String? zipcode,
    int? smokingStatus,
    int? alcoholConsumption,
    int? stressLevel,
    int? dailyStep,
    double? sleepHour,
    String? waterConsumptionWeek,
    String? overallDietQuality,
    String? fastFoodFrequency,
    String? strengthTrainingWeek,
    String? workoutWeek,
    int? isAthletic,
    int? toned,
    int? lean,
    int? muscular,
    int? curvyFit,
    int? diabetes,
    int? highBloodPressure,
    int? highCholesterol,
    int? heartDisease,
    int? asthma,
    int? athritis,
    int? depression,
    int? anxiety,
    int? sleepApnea,
    int? thyroidIssue,
    String? currentMedication,
  }) async {
    isSavingProfile.value = true;
    try {
      final updatedProfile = personalDetail.value.copyWith(
        fullName: fullName,
        age: age,
        gender: gender,
        heightCm: heightCm,
        weightKg: weightKg,
        activityLevel: activityLevel,
        primaryGoal: primaryGoal,
        unitSystem: unitSystem,
        bodyFat: bodyFat,
        location: location,
        zipcode: zipcode,
        smokingStatus: smokingStatus,
        alcoholConsumption: alcoholConsumption,
        stressLevel: stressLevel,
        dailyStep: dailyStep,
        sleepHour: sleepHour,
        waterConsumptionWeek: waterConsumptionWeek,
        overallDietQuality: overallDietQuality,
        fastFoodFrequency: fastFoodFrequency,
        strengthTrainingWeek: strengthTrainingWeek,
        workoutWeek: workoutWeek,
        isAthletic: isAthletic,
        toned: toned,
        lean: lean,
        muscular: muscular,
        curvyFit: curvyFit,
        diabetes: diabetes,
        highBloodPressure: highBloodPressure,
        highCholesterol: highCholesterol,
        heartDisease: heartDisease,
        asthma: asthma,
        athritis: athritis,
        depression: depression,
        anxiety: anxiety,
        sleepApnea: sleepApnea,
        thyroidIssue: thyroidIssue,
        currentMedication: currentMedication,
      );

      final responseMap = await UserSettingsService.updateProfile(
        profile: updatedProfile,
        imagePath: selectedImagePath.value,
      );

      debugPrint("saveProfile: responseMap received: $responseMap");

      if (responseMap != null) {
        debugPrint(
            "saveProfile: responseMap['success']: ${responseMap['success']} (type: ${responseMap['success'].runtimeType})");

        if (responseMap['success'] == true) {
          final responseData = responseMap['data'];
          debugPrint(
              "saveProfile: Response data present: ${responseData != null}");

          // If the response contains a valid profile, use it.
          // Otherwise, use the updatedProfile we just sent (fallback).
          if (responseData != null && responseData['profile'] != null) {
            debugPrint("saveProfile: Updating profile from response data");
            final apiProfile = UserPersonalDetail.fromJson(responseMap);
            personalDetail.value = apiProfile.copyWith(
              unitSystem: updatedProfile.unitSystem,
              fullName: apiProfile.fullName.isEmpty
                  ? updatedProfile.fullName
                  : apiProfile.fullName,
              location:
                  (apiProfile.location == null || apiProfile.location!.isEmpty)
                      ? updatedProfile.location
                      : apiProfile.location,
              zipcode:
                  (apiProfile.zipcode == null || apiProfile.zipcode!.isEmpty)
                      ? updatedProfile.zipcode
                      : apiProfile.zipcode,
              bodyFat:
                  (apiProfile.bodyFat == null || apiProfile.bodyFat!.isEmpty)
                      ? updatedProfile.bodyFat
                      : apiProfile.bodyFat,
              smokingStatus:
                  apiProfile.smokingStatus ?? updatedProfile.smokingStatus,
              alcoholConsumption: apiProfile.alcoholConsumption ??
                  updatedProfile.alcoholConsumption,
              stressLevel: apiProfile.stressLevel ?? updatedProfile.stressLevel,
              dailyStep: apiProfile.dailyStep ?? updatedProfile.dailyStep,
              sleepHour: apiProfile.sleepHour ?? updatedProfile.sleepHour,
              waterConsumptionWeek: apiProfile.waterConsumptionWeek ??
                  updatedProfile.waterConsumptionWeek,
              overallDietQuality: (apiProfile.overallDietQuality == null ||
                      apiProfile.overallDietQuality!.isEmpty)
                  ? updatedProfile.overallDietQuality
                  : apiProfile.overallDietQuality,
              fastFoodFrequency: (apiProfile.fastFoodFrequency == null ||
                      apiProfile.fastFoodFrequency!.isEmpty)
                  ? updatedProfile.fastFoodFrequency
                  : apiProfile.fastFoodFrequency,
              strengthTrainingWeek: (apiProfile.strengthTrainingWeek == null ||
                      apiProfile.strengthTrainingWeek!.isEmpty)
                  ? updatedProfile.strengthTrainingWeek
                  : apiProfile.strengthTrainingWeek,
              workoutWeek: (apiProfile.workoutWeek == null ||
                      apiProfile.workoutWeek!.isEmpty)
                  ? updatedProfile.workoutWeek
                  : apiProfile.workoutWeek,
              isAthletic: apiProfile.isAthletic ?? updatedProfile.isAthletic,
              toned: apiProfile.toned ?? updatedProfile.toned,
              lean: apiProfile.lean ?? updatedProfile.lean,
              muscular: apiProfile.muscular ?? updatedProfile.muscular,
              curvyFit: apiProfile.curvyFit ?? updatedProfile.curvyFit,
              diabetes: apiProfile.diabetes ?? updatedProfile.diabetes,
              highBloodPressure: apiProfile.highBloodPressure ??
                  updatedProfile.highBloodPressure,
              highCholesterol:
                  apiProfile.highCholesterol ?? updatedProfile.highCholesterol,
              heartDisease:
                  apiProfile.heartDisease ?? updatedProfile.heartDisease,
              asthma: apiProfile.asthma ?? updatedProfile.asthma,
              athritis: apiProfile.athritis ?? updatedProfile.athritis,
              depression: apiProfile.depression ?? updatedProfile.depression,
              anxiety: apiProfile.anxiety ?? updatedProfile.anxiety,
              sleepApnea: apiProfile.sleepApnea ?? updatedProfile.sleepApnea,
              thyroidIssue:
                  apiProfile.thyroidIssue ?? updatedProfile.thyroidIssue,
              currentMedication: (apiProfile.currentMedication == null ||
                      apiProfile.currentMedication!.isEmpty)
                  ? updatedProfile.currentMedication
                  : apiProfile.currentMedication,
            );
          } else {
            debugPrint(
                "saveProfile: Updating profile from input data (fallback)");
            personalDetail.value = updatedProfile;
          }

          await _measurementController.setSystem(updatedProfile.unitSystem);
          selectedImagePath.value = null; // Reset after success
          return true;
        } else {
          debugPrint("saveProfile: success flag is not true");
        }
      } else {
        debugPrint("saveProfile: responseMap is null");
      }
      return false;
    } catch (e, stack) {
      debugPrint("saveProfile: Exception occurred: $e");
      debugPrint("saveProfile: StackTrace: $stack");
      return false;
    } finally {
      isSavingProfile.value = false;
    }
  }

  void updatePersonalDetail({
    required String fullName,
    required String age,
    required String gender,
    required String heightCm,
    required String weightKg,
    required String primaryGoal,
  }) {
    personalDetail.value = personalDetail.value.copyWith(
      fullName: fullName,
      age: age,
      gender: gender,
      heightCm: heightCm,
      weightKg: weightKg,
      primaryGoal: primaryGoal,
    );
  }

  void selectPlan(int index) {
    subscriptionPlans.value = subscriptionPlans
        .asMap()
        .entries
        .map(
          (entry) => entry.value.copyWith(isSelected: entry.key == index),
        )
        .toList();
  }

  void setBillingCycle(String cycle) {
    selectedBillingCycle.value = cycle;
  }

  void _applyNotificationPayload(Map<String, dynamic> data) {
    notificationSettingsId.value = _toInt(data['id']);
    _coachMessagesEnabled.value =
        _asBoolFlag(data['coach_messages'] ?? data['client_messages']);
    _goalUpdatesEnabled.value = _asBoolFlag(data['goal_updates']);
    _checkInReminderEnabled.value = _asBoolFlag(
      data['auto_remind_missed_checkins'] ??
          data['check_in_reminder_alerts'] ??
          data['missed_checkin_alerts'],
    );
    _aiInsightsEnabled.value = _asBoolFlag(data['ai_insights']);
    _subscriptionUpdatesEnabled.value =
        _asBoolFlag(data['subscription_updates']);

    _syncNotifications();
  }

  void _applyNotificationSelection(int index, bool value) {
    switch (index) {
      case 0:
        _coachMessagesEnabled.value = value;
        break;
      case 1:
        _goalUpdatesEnabled.value = value;
        break;
      case 2:
        _checkInReminderEnabled.value = value;
        break;
      case 3:
        _aiInsightsEnabled.value = value;
        break;
      case 4:
        _subscriptionUpdatesEnabled.value = value;
        break;
      default:
        break;
    }
  }

  void _syncNotifications() {
    notifications.assignAll(<SettingsNotificationItem>[
      SettingsNotificationItem(
        title: 'Coach messages',
        subtitle: 'Instant alerts when your coach writes to you',
        enabled: _coachMessagesEnabled.value,
      ),
      SettingsNotificationItem(
        title: 'Goal Updates',
        subtitle:
            'Alerts when a coach approves, edits, or comments on your goals.',
        enabled: _goalUpdatesEnabled.value,
      ),
      SettingsNotificationItem(
        title: 'Check-in & Reminder Alerts',
        subtitle: 'Reminders for scheduled check-ins, habits, or missed logs.',
        enabled: _checkInReminderEnabled.value,
      ),
      SettingsNotificationItem(
        title: 'AI Insights & Recommendations',
        subtitle:
            'Notifications when new AI-generated insights or suggestions are available.',
        enabled: _aiInsightsEnabled.value,
      ),
      SettingsNotificationItem(
        title: 'Subscription & Account Updates',
        subtitle:
            'Billing reminders, plan changes, and important account notices.',
        enabled: _subscriptionUpdatesEnabled.value,
      ),
    ]);
  }

  void _showSettingsMessage(String message, {required bool isError}) {
    if (isError) {
      EasyLoading.showError(message);
      return;
    }
    EasyLoading.showSuccess(message);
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

  bool _asBoolFlag(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value == 1;

    final String normalized = (value ?? '').toString().trim().toLowerCase();
    return normalized == '1' ||
        normalized == 'true' ||
        normalized == 'yes' ||
        normalized == 'success';
  }

  int? _toInt(dynamic value) {
    return int.tryParse((value ?? '').toString().trim());
  }

  Map<String, dynamic>? _asStringMap(dynamic value) {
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
