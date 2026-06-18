import 'dart:async';
import 'dart:io';

import 'package:biovue/core/core.dart';
import 'package:biovue/core/services/app_flow_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

// ─── Goal item data class (plain Dart, no model layer) ───────────────────────
class GoalOption {
  final String title;
  final String subtitle;

  const GoalOption({required this.title, required this.subtitle});
}

class MedicalCondition {
  final String title;
  final String category;

  const MedicalCondition({required this.title, required this.category});
}

class CreateProfileController extends GetxController {
  CreateProfileController({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final int totalSteps = 5;
  final RxBool isSubmitting = false.obs;
  final NetworkCaller _networkCaller;
  final MeasurementSystemController _measurementController =
      MeasurementSystemController.ensureRegistered();
  final ImagePicker _picker = ImagePicker();

  // ─── Step 1: Terms ────────────────────────────────────────────────────────

  final RxBool isAgreed = false.obs;

  String get stepOnePageHeading =>
      'Before we begin, please review and accept our terms';

  String get stepOneSection1Title => 'Educational Use Only';
  String get stepOneSection1Body =>
      'BioVue Digital Wellness provides educational visualizations based on '
      'lifestyle data and medical research. Our projections are illustrative '
      'and not medical advice. Always consult qualified healthcare '
      'professionals for medical decisions.';

  String get stepOneSection2Title => 'Data Privacy & Security';
  List<String> get stepOnePrivacyBullets => const [
        'Your health data and photos are stored securely and encrypted',
        'We comply with GDPR and CCPA privacy regulations',
        'You can delete all your data at any time from your account settings',
        'Your data is never shared with third parties without explicit consent',
      ];

  String get stepOneSection3Title => 'AI-Generated Content';
  String get stepOneSection3Body =>
      'Future body projections are generated using AI technology based on '
      'your inputs. Results are estimates and individual outcomes may vary '
      'significantly.';

  String get stepOneAgreementTitle =>
      'I understand and agree to the terms above.';
  String get stepOneAgreementSubtitle =>
      'I acknowledge that BioVue provides educational insights only and not '
      'medical advice.';

  void toggleAgreement() {
    isAgreed.value = !isAgreed.value;
  }

  // ─── Step 2: Basic info ────────────────────────────────────────────────────

  final TextEditingController ageController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController bodyFatController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController zipcodeController = TextEditingController();

  final Rxn<File> selectedProfileImage = Rxn<File>();
  final RxBool isCameraGranted = StorageService.cameraAccessGranted.obs;
  final RxBool isGalleryGranted = StorageService.galleryAccessGranted.obs;

  final RxnString selectedSex = RxnString(null);
  final RxString selectedMeasurementSystem =
      MeasurementSystemController.ensureRegistered().currentSystem.obs;

  final List<String> sexOptions = const ['Male', 'Female', 'Other'];
  List<String> get measurementSystemOptions => _measurementController.options;
  String get selectedHeightUnit => _measurementController
      .heightUnitLabelFor(selectedMeasurementSystem.value);
  String get selectedWeightUnit => _measurementController
      .weightUnitLabelFor(selectedMeasurementSystem.value);

  String get stepTwoSectionTitle => 'Tell Us a Bit About You';
  String get stepTwoSectionSubtitle =>
      "We'll use this to personalize your experience";
  String get stepTwoBodyFatHint =>
      'If known, this improves metabolic calculations';

  void onSexChanged(String? value) => selectedSex.value = value;

  void onMeasurementSystemChanged(String? value) {
    if (value == null || value == selectedMeasurementSystem.value) {
      return;
    }

    final String previousSystem = selectedMeasurementSystem.value;
    heightController.text = _measurementController.convertDisplayedHeight(
      heightController.text.trim(),
      fromSystem: previousSystem,
      toSystem: value,
    );
    weightController.text = _measurementController.convertDisplayedWeight(
      weightController.text.trim(),
      fromSystem: previousSystem,
      toSystem: value,
    );

    selectedMeasurementSystem.value = value;
    _measurementController.setSystem(value);
  }

  // ─── Step 3: Lifestyle ─────────────────────────────────────────────────────

  final TextEditingController dailyStepsController = TextEditingController();
  final TextEditingController workoutPerWeekController =
      TextEditingController();
  final TextEditingController sleepHoursController = TextEditingController();
  final TextEditingController waterConsumptionController =
      TextEditingController();

  final RxnString selectedSmokingStatus = RxnString(null);
  final RxnString selectedAlcoholConsumption = RxnString(null);
  final RxnString selectedStrengthTraining = RxnString(null);
  final RxnString selectedDietQuality = RxnString(null);
  final RxnString selectedFastFoodFrequency = RxnString(null);
  final RxnString selectedStressLevel = RxnString(null);
  final TextEditingController currentMedicationController =
      TextEditingController();

  final List<String> smokingOptions = const [
    'Yes',
    'No',
  ];

  final List<String> alcoholOptions = const [
    'Yes',
    'No',
  ];

  final List<String> strengthTrainingOptions = const [
    'Never',
    '1x per week',
    '2x per week',
    '3x per week',
    '4+ per week',
  ];

  final List<String> dietQualityOptions = const [
    'Poor',
    'Fair',
    'Good',
    'Very Good',
    'Excellent',
  ];

  final List<String> fastFoodOptions = const [
    'Never',
    'Rarely',
    '1–2x per week',
    '3–4x per week',
    'Daily',
  ];

  final List<String> stressLevelOptions = const [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '10',
  ];

  String get stepThreeSectionTitle => 'Lifestyle Habits';
  String get stepThreeSectionSubtitle =>
      'Your daily habits shape your future health';

  void onSmokingChanged(String? v) => selectedSmokingStatus.value = v;
  void onAlcoholChanged(String? v) => selectedAlcoholConsumption.value = v;
  void onStrengthChanged(String? v) => selectedStrengthTraining.value = v;
  void onDietChanged(String? v) => selectedDietQuality.value = v;
  void onFastFoodChanged(String? v) => selectedFastFoodFrequency.value = v;
  void onStressChanged(String? v) => selectedStressLevel.value = v;

  // ─── Step 4: Goals ─────────────────────────────────────────────────────────

  final List<GoalOption> goalOptions = const [
    GoalOption(
        title: 'Athletic', subtitle: 'Well-rounded fitness, moderate muscle'),
    GoalOption(title: 'Lean', subtitle: 'Slim build, low body fat'),
    GoalOption(title: 'Curvy-Fit', subtitle: 'Curves with muscle tone'),
    GoalOption(title: 'Toned', subtitle: 'Lean with visible muscle definition'),
    GoalOption(title: 'Muscular', subtitle: 'High muscle mass, strong build'),
  ];

  final RxnInt selectedGoalIndex = RxnInt();

  String get stepFourSectionTitle => 'Your Health Goals';
  String get stepFourSectionSubtitle =>
      'Choose one goal to shape your healthy trajectory';

  void selectGoal(int index) {
    selectedGoalIndex.value = selectedGoalIndex.value == index ? null : index;
  }

  bool isGoalSelected(int index) => selectedGoalIndex.value == index;

  // ─── Step 5: Medical history ───────────────────────────────────────────────

  final List<MedicalCondition> conditions = const [
    MedicalCondition(title: 'Diabetes', category: 'Metabolic'),
    MedicalCondition(title: 'Heart Disease', category: 'Chronic'),
    MedicalCondition(title: 'High Blood Pressure', category: 'Metabolic'),
    MedicalCondition(title: 'High Cholesterol', category: 'Chronic'),
    MedicalCondition(title: 'Asthma', category: 'Metabolic'),
    MedicalCondition(title: 'Arthritis', category: 'Chronic'),
    MedicalCondition(title: 'Depression', category: 'Mental Health'),
    MedicalCondition(title: 'Anxiety', category: 'Mental Health'),
    MedicalCondition(title: 'Sleep Apnea', category: 'General'),
    MedicalCondition(title: 'Thyroid Issues', category: 'Metabolic'),
  ];

  final RxSet<int> selectedConditionIndices = <int>{}.obs;

  String get stepFiveSectionTitle => 'Medical History';
  String get stepFiveSectionSubtitle =>
      'Help us understand your health background for a safer and more accurate experience.';

  void toggleCondition(int index) {
    if (selectedConditionIndices.contains(index)) {
      selectedConditionIndices.remove(index);
    } else {
      selectedConditionIndices.add(index);
    }
  }

  bool isConditionSelected(int index) =>
      selectedConditionIndices.contains(index);

  List<String> get selectedConditionTitles =>
      selectedConditionIndices.map((i) => conditions[i].title).toList();

  // ─── Step helpers ──────────────────────────────────────────────────────────

  String stepLabel(int step) => 'STEP $step OF $totalSteps';

  int progressPercentForStep(int step) {
    final int clamped = step < 1 ? 1 : (step > totalSteps ? totalSteps : step);
    return clamped * 20;
  }

  String progressLabel(int step) => '${progressPercentForStep(step)}% Complete';

  // ─── Validation ────────────────────────────────────────────────────────────

  String? _validateStepTwo() {
    final age = ageController.text.trim();
    final height = heightController.text.trim();
    final weight = weightController.text.trim();
    final bodyFat = bodyFatController.text.trim();
    final location = locationController.text.trim();
    final zipcode = zipcodeController.text.trim();

    if (age.isEmpty || int.tryParse(age) == null) {
      return 'Please enter a valid age.';
    }
    if (selectedSex.value == null) {
      return 'Please select your sex.';
    }
    if (height.isEmpty || double.tryParse(height) == null) {
      return 'Please enter a valid height.';
    }
    if (weight.isEmpty || double.tryParse(weight) == null) {
      return 'Please enter a valid weight.';
    }
    if (bodyFat.isEmpty || double.tryParse(bodyFat) == null) {
      return 'Please enter a valid body fat percentage.';
    }
    if (location.isEmpty) {
      return 'Please enter your location.';
    }
    if (zipcode.isEmpty) {
      return 'Please enter your zip code.';
    }
    return null;
  }

  String? _validateStepThree() {
    if (selectedSmokingStatus.value == null) {
      return 'Please select your smoking status.';
    }
    if (selectedAlcoholConsumption.value == null) {
      return 'Please select your alcohol consumption.';
    }
    final String stepsRaw = dailyStepsController.text.trim();
    final int? steps = int.tryParse(stepsRaw);
    if (stepsRaw.isEmpty || steps == null || steps <= 0) {
      return 'Please enter valid daily steps.';
    }
    final String workoutsRaw = workoutPerWeekController.text.trim();
    final int? workouts = int.tryParse(workoutsRaw);
    if (workoutsRaw.isEmpty || workouts == null || workouts < 0) {
      return 'Please enter valid workouts per week.';
    }
    if (selectedStrengthTraining.value == null) {
      return 'Please select strength training frequency.';
    }
    final String sleepHours = sleepHoursController.text.trim();
    final double? sleep = double.tryParse(sleepHours);
    if (sleepHours.isEmpty || sleep == null || sleep <= 0 || sleep > 24) {
      return 'Please enter valid sleep hours.';
    }
    if (selectedDietQuality.value == null) {
      return 'Please select your diet quality.';
    }
    if (selectedFastFoodFrequency.value == null) {
      return 'Please select fast food frequency.';
    }
    if (selectedStressLevel.value == null) {
      return 'Please select your stress level.';
    }
    final String water = waterConsumptionController.text.trim();
    final int? waterInt = int.tryParse(water);
    if (water.isEmpty || waterInt == null || waterInt <= 0) {
      return 'Please enter valid water consumption.';
    }
    return null;
  }

  String? _validateStepFour() {
    if (selectedGoalIndex.value == null) {
      return 'Please select one health goal to continue.';
    }
    return null;
  }

  Future<void> pickProfileImage({required ImageSource source}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (image == null) return;
      selectedProfileImage.value = File(image.path);
      EasyLoading.showSuccess('Your photo is ready to use.');
    } catch (error) {
      _showUserMessage(
        'We could not add your photo. Please try again.',
        isSuccess: false,
      );
    }
  }

  Future<void> setCameraPermission(bool granted) async {
    isCameraGranted.value = granted;
    await StorageService.saveCameraAccessGranted(granted);
  }

  Future<void> setGalleryPermission(bool granted) async {
    isGalleryGranted.value = granted;
    await StorageService.saveGalleryAccessGranted(granted);
  }

  // ─── Step flow ─────────────────────────────────────────────────────────────

  Future<void> onContinueStepOne() async {
    if (isSubmitting.value) {
      return;
    }

    if (!isAgreed.value) {
      return;
    }

    isSubmitting.value = true;

    try {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          Get.toNamed('/stepTwoScreen');
        } catch (navError) {}
      });
    } catch (e) {
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> onContinueStepTwo() async {
    if (isSubmitting.value) {
      return;
    }

    final error = _validateStepTwo();
    if (error != null) {
      _showUserMessage(error, isSuccess: false);
      return;
    }

    isSubmitting.value = true;

    try {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          Get.toNamed('/stepThreeScreen');
        } catch (navError) {}
      });
    } catch (e) {
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> onContinueStepThree() async {
    if (isSubmitting.value) {
      return;
    }

    final error = _validateStepThree();
    if (error != null) {
      _showUserMessage(error, isSuccess: false);
      return;
    }

    isSubmitting.value = true;

    try {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          Get.toNamed('/stepFourScreen');
        } catch (navError) {}
      });
    } catch (e) {
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> onContinueStepFour() async {
    if (isSubmitting.value) {
      return;
    }

    final error = _validateStepFour();
    if (error != null) {
      _showUserMessage(error, isSuccess: false);
      return;
    }

    isSubmitting.value = true;

    try {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          Get.toNamed('/stepFiveScreen');
        } catch (navError) {}
      });
    } catch (e) {
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> onSubmitStepFive() async {
    if (isSubmitting.value) {
      return;
    }

    final String userIdRaw = (StorageService.userId ?? '').trim();
    final String userType = (StorageService.userType ?? '').trim();
    if (userIdRaw.isEmpty) {
      _showUserMessage(
        'Please sign in again to continue.',
        isSuccess: false,
      );
      return;
    }
    if (userType.isEmpty) {
      _showUserMessage(
        'Please sign in again to continue.',
        isSuccess: false,
      );
      return;
    }

    isSubmitting.value = true;

    try {
      EasyLoading.show(
        status: 'Saving your profile...',
        maskType: EasyLoadingMaskType.black,
      );
      final String? authToken = _authorizationToken;
      final Map<String, dynamic> profilePayload = _buildProfilePayload(
        userIdRaw: userIdRaw,
        userType: userType,
      );
      final File? imageFile = selectedProfileImage.value;

      final profileResponse = imageFile != null
          ? await _networkCaller.multipartRequest(
              ApiEndpoints.profile,
              method: 'POST',
              token: authToken,
              headers: const <String, String>{'Accept': 'application/json'},
              fields: _toMultipartFields(profilePayload),
              files: await _buildMultipartParts(imageFile, profilePayload),
            )
          : await _networkCaller.postRequest(
              ApiEndpoints.profile,
              body: profilePayload,
              token: authToken,
            );
      final dynamic responseBody = profileResponse.responseData;
      AppLoggerHelper.debug('Profile Create: $responseBody');
      if (!profileResponse.isSuccess ||
          !_responseSuccessFlag(profileResponse.responseData)) {
        throw Exception(
          _resolveErrorMessage(
            profileResponse.responseData,
            profileResponse.errorMessage,
            defaultMessage: 'Profile creation failed',
          ),
        );
      }

      // Mark profile as completed so Welcome/Splash don't redirect to camera.
      await StorageService.setProfileCompletedMessage('complete');
      EasyLoading.showSuccess('Your profile has been saved.');
      // Previous flow used an intermediate welcome/pricing step here.
      // The new flow sends the user straight into their allowed dashboard.
      Get.offAllNamed(AppFlowService.resolveDashboardRoute());

      // insights (run in parallel in the background to reduce wait time)
      final dynamic userIdPayload = int.tryParse(userIdRaw) ?? userIdRaw.trim();
      unawaited(Future.wait([
        _networkCaller.postRequest(
          ApiEndpoints.insightsFetch,
          body: {'user_id': userIdPayload},
          token: authToken,
        ),
        _networkCaller.postRequest(
          ApiEndpoints.futureInsightsFetch,
          body: {
            'user_id': userIdPayload,
            'timeframe': '5 years',
          },
          token: authToken,
        ),
      ]).then((results) {
        final insightsResponse = results[0];
        final futureInsightsResponse = results[1];

        AppLoggerHelper.debug("Insights: $insightsResponse");
        AppLoggerHelper.debug("Future Insights: $futureInsightsResponse");
      }).catchError((error) {
        AppLoggerHelper.error('Insights background fetch failed', error);
      }));
    } catch (e) {
      _showUserMessage(
        _friendlyErrorMessage(_normalizeError(e)),
        isSuccess: false,
      );
    } finally {
      isSubmitting.value = false;
      EasyLoading.dismiss();
    }
  }

  // ─── Helpers ────────────────────────────────────────────────────────────────

  void _showUserMessage(String message, {required bool isSuccess}) {
    if (isSuccess) {
      EasyLoading.showSuccess(message);
      return;
    }
    EasyLoading.showError(message);
  }

  String _normalizeError(Object error) {
    final raw = error.toString();
    return raw.startsWith('Exception: ')
        ? raw.replaceFirst('Exception: ', '').trim()
        : raw;
  }

  String _friendlyErrorMessage(String message) {
    final String normalized = message.trim();
    if (normalized.isEmpty) {
      return 'Something went wrong. Please try again.';
    }

    final String lower = normalized.toLowerCase();
    if (lower.contains('unauthorized') ||
        lower.contains('missing user') ||
        lower.contains('missing user type') ||
        lower.contains('token')) {
      return 'Please sign in again to continue.';
    }
    if (lower.contains('timeout')) {
      return 'The request is taking longer than expected. Please try again.';
    }
    if (lower.contains('failed') || lower.contains('error')) {
      return 'We could not save your profile right now. Please try again.';
    }

    return normalized;
  }

  // ─── Payload ────────────────────────────────────────────────────────────────

  Map<String, dynamic> _buildProfilePayload({
    required String userIdRaw,
    required String userType,
  }) {
    final Map<String, dynamic> payload = <String, dynamic>{
      // Required identifiers.
      'user_id': int.tryParse(userIdRaw) ?? userIdRaw,
      'user_type': userType,

      // Step 1.
      'agreed_terms': isAgreed.value ? 1 : 0,

      // Step 2.
      'age': _toInt(ageController.text.trim()),
      'sex': selectedSex.value,
      'unit': _apiUnitValue,
      'height': _measurementController.heightToMetricValue(
        heightController.text.trim(),
        system: selectedMeasurementSystem.value,
      ),
      'weight': _measurementController.weightToMetricValue(
        weightController.text.trim(),
        system: selectedMeasurementSystem.value,
      ),
      'body_fat': bodyFatController.text.trim(),
      'location': locationController.text.trim(),
      'zipcode': zipcodeController.text.trim(),

      // Step 3.
      'smoking_status': _yesNoToFlag(selectedSmokingStatus.value),
      'alcohol_consumption': _yesNoToFlag(selectedAlcoholConsumption.value),
      'stress_level': (selectedStressLevel.value ?? '').trim(),
      'daily_step': _toInt(dailyStepsController.text.trim()),
      'sleep_hour': _toDouble(sleepHoursController.text.trim()),
      'water_consumption_week': _toInt(waterConsumptionController.text.trim()),
      'overall_diet_quality': selectedDietQuality.value,
      'fast_food_frequency': selectedFastFoodFrequency.value,
      'strength_training_week': selectedStrengthTraining.value,
      'workout_week': workoutPerWeekController.text.trim(),

      // Step 4.
      'is_athletic': _isGoalSelected('Athletic'),
      'lean': _isGoalSelected('Lean'),
      'curvy_fit': _isGoalSelected('Curvy-Fit'),
      'toned': _isGoalSelected('Toned'),
      'muscular': _isGoalSelected('Muscular'),
    };

    if (selectedProfileImage.value != null) {
      payload['image'] = selectedProfileImage.value!.path;
    }

    // Step 5 (medical history).
    payload.addAll(_medicalHistoryPayload());

    return payload;
  }

  Map<String, dynamic> _medicalHistoryPayload() {
    bool has(String name) =>
        selectedConditionTitles.any((c) => c.toLowerCase() == name);

    return <String, dynamic>{
      'diabetes': has('diabetes') ? 1 : 0,
      'high_blood_pressure': has('high blood pressure') ? 1 : 0,
      'high_cholesterol': has('high cholesterol') ? 1 : 0,
      'heart_disease': has('heart disease') ? 1 : 0,
      'asthma': has('asthma') ? 1 : 0,
      // API uses "athritis" in response, keep the same key.
      'athritis': has('arthritis') ? 1 : 0,
      'depression': has('depression') ? 1 : 0,
      'anxiety': has('anxiety') ? 1 : 0,
      'sleep_apnea': has('sleep apnea') ? 1 : 0,
      'thyroid_issue': has('thyroid issues') ? 1 : 0,
      'current_medication': currentMedicationController.text.trim(),
    };
  }

  int _isGoalSelected(String goalTitle) {
    final int? index = selectedGoalIndex.value;
    if (index == null || index < 0 || index >= goalOptions.length) {
      return 0;
    }
    final bool isSelected =
        goalOptions[index].title.toLowerCase() == goalTitle.toLowerCase();
    return isSelected ? 1 : 0;
  }

  String get _apiUnitValue {
    final String normalized =
        selectedMeasurementSystem.value.trim().toLowerCase();
    return normalized == 'imperial' ? 'imperial' : 'metric';
  }

  Map<String, String> _toMultipartFields(Map<String, dynamic> payload) {
    final Map<String, String> fields = <String, String>{};
    payload.forEach((String key, dynamic value) {
      if (key == 'image' || value == null || value is List) {
        return;
      }
      fields[key] = value.toString();
    });
    return fields;
  }

  Future<List<http.MultipartFile>> _buildMultipartParts(
    File imageFile,
    Map<String, dynamic> payload,
  ) async {
    return <http.MultipartFile>[
      await http.MultipartFile.fromPath('image', imageFile.path),
    ];
  }

  int? _toInt(String raw) => int.tryParse(raw);
  double? _toDouble(String raw) => double.tryParse(raw);

  int _yesNoToFlag(String? value) {
    final String v = (value ?? '').trim().toLowerCase();
    return v == 'yes' || v == 'true' || v == '1' ? 1 : 0;
  }

  // ─── Auth & errors ─────────────────────────────────────────────────────────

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

  bool _responseSuccessFlag(dynamic data) {
    if (data is Map<String, dynamic>) {
      final dynamic success = data['success'] ?? data['status'];
      if (success is bool) return success;
      if (success is String) return success.toLowerCase() == 'true';
      if (success is num) return success == 1;
    }
    return true;
  }

  String _resolveErrorMessage(
    dynamic data,
    String fallback, {
    required String defaultMessage,
  }) {
    if (data is Map<String, dynamic>) {
      final dynamic apiMessage =
          data['message'] ?? data['error'] ?? data['detail'];
      if (apiMessage != null && apiMessage.toString().trim().isNotEmpty) {
        return apiMessage.toString().trim();
      }
    }

    return fallback.isNotEmpty ? fallback : defaultMessage;
  }

  @override
  void onClose() {
    ageController.dispose();
    heightController.dispose();
    weightController.dispose();
    bodyFatController.dispose();
    locationController.dispose();
    zipcodeController.dispose();
    dailyStepsController.dispose();
    workoutPerWeekController.dispose();
    sleepHoursController.dispose();
    waterConsumptionController.dispose();
    currentMedicationController.dispose();
    super.onClose();
  }
}
