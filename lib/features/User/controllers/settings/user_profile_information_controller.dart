import 'package:biovue/core/common/controllers/measurement_system_controller.dart';
import 'package:biovue/features/User/controllers/settings/user_settings_controller.dart';
import 'package:biovue/features/User/presentation/settings/models/user_settings_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';

class UserProfileGoalChoice {
  final String title;
  final String subtitle;

  const UserProfileGoalChoice({
    required this.title,
    required this.subtitle,
  });
}

class UserProfileMedicalChoice {
  final String title;
  final String subtitle;

  const UserProfileMedicalChoice({
    required this.title,
    required this.subtitle,
  });
}

class UserProfileInformationController extends GetxController {
  UserProfileInformationController({UserSettingsController? settingsController})
      : _settingsController = settingsController ??
            (Get.isRegistered<UserSettingsController>()
                ? Get.find<UserSettingsController>()
                : Get.put(UserSettingsController()));

  static const List<String> yesNoOptions = <String>['Yes', 'No'];
  static const List<String> dietQualityOptions = <String>[
    'Poor',
    'Fair',
    'Good',
    'Very Good',
    'Excellent',
  ];
  static const List<String> fastFoodOptions = <String>[
    'Never',
    'Rarely',
    '1–2x per week',
    '3–4x per week',
    'Daily',
  ];
  static const List<String> strengthTrainingOptions = <String>[
    'Never',
    '1x per week',
    '2x per week',
    '3x per week',
    '4+ per week',
  ];
  static const List<String> stressLevelOptions = <String>[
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
  static const List<UserProfileGoalChoice> goalChoices =
      <UserProfileGoalChoice>[
    UserProfileGoalChoice(
      title: 'Athletic',
      subtitle: 'Well-rounded fitness, moderate muscle',
    ),
    UserProfileGoalChoice(
      title: 'Lean',
      subtitle: 'Slim build, low body fat',
    ),
    UserProfileGoalChoice(
      title: 'Curvy-Fit',
      subtitle: 'Curves with muscle tone',
    ),
    UserProfileGoalChoice(
      title: 'Toned',
      subtitle: 'Lean with visible muscle definition',
    ),
    UserProfileGoalChoice(
      title: 'Muscular',
      subtitle: 'High muscle mass, strong build',
    ),
  ];
  static const List<UserProfileMedicalChoice> medicalChoices =
      <UserProfileMedicalChoice>[
    UserProfileMedicalChoice(title: 'Diabetes', subtitle: 'Metabolic'),
    UserProfileMedicalChoice(title: 'Heart Disease', subtitle: 'Chronic'),
    UserProfileMedicalChoice(
      title: 'High Blood Pressure',
      subtitle: 'Metabolic',
    ),
    UserProfileMedicalChoice(
      title: 'High Cholesterol',
      subtitle: 'Chronic',
    ),
    UserProfileMedicalChoice(title: 'Asthma', subtitle: 'Metabolic'),
    UserProfileMedicalChoice(title: 'Arthritis', subtitle: 'Chronic'),
    UserProfileMedicalChoice(title: 'Depression', subtitle: 'Mental Health'),
    UserProfileMedicalChoice(title: 'Anxiety', subtitle: 'Mental Health'),
    UserProfileMedicalChoice(title: 'Sleep Apnea', subtitle: 'General'),
    UserProfileMedicalChoice(
      title: 'Thyroid Issues',
      subtitle: 'Metabolic',
    ),
  ];

  final UserSettingsController _settingsController;
  final MeasurementSystemController _measurementController =
      MeasurementSystemController.ensureRegistered();

  late final TextEditingController fullNameController;
  late final TextEditingController ageController;
  late final TextEditingController heightController;
  late final TextEditingController weightController;
  late final TextEditingController primaryGoalController;
  late final TextEditingController bodyFatController;
  late final TextEditingController locationController;
  late final TextEditingController zipcodeController;
  late final TextEditingController dailyStepsController;
  late final TextEditingController workoutPerWeekController;
  late final TextEditingController sleepHoursController;
  late final TextEditingController waterConsumptionController;
  late final TextEditingController currentMedicationController;

  late final FocusNode fullNameFocus;
  late final FocusNode ageFocus;
  late final FocusNode heightFocus;
  late final FocusNode weightFocus;
  late final FocusNode primaryGoalFocus;
  late final FocusNode bodyFatFocus;
  late final FocusNode locationFocus;
  late final FocusNode zipcodeFocus;
  late final FocusNode dailyStepsFocus;
  late final FocusNode workoutPerWeekFocus;
  late final FocusNode sleepHoursFocus;
  late final FocusNode waterConsumptionFocus;
  late final FocusNode currentMedicationFocus;

  final RxString selectedGender = 'Male'.obs;
  final RxString selectedUnitSystem = 'Imperial'.obs;
  final RxString selectedActivityLevel = 'Moderate'.obs;
  final RxnString selectedSmokingStatus = RxnString();
  final RxnString selectedAlcoholConsumption = RxnString();
  final RxnString selectedStrengthTraining = RxnString();
  final RxnString selectedDietQuality = RxnString();
  final RxnString selectedFastFoodFrequency = RxnString();
  final RxnString selectedStressLevel = RxnString();
  final RxSet<String> selectedGoalTitles = <String>{}.obs;
  final RxSet<String> selectedMedicalConditions = <String>{}.obs;

  Worker? _profileWorker;

  RxBool get isLoadingProfile => _settingsController.isLoadingProfile;
  RxBool get hasResolvedProfile => _settingsController.hasResolvedProfile;
  RxBool get isSavingProfile => _settingsController.isSavingProfile;
  RxnString get selectedImagePath => _settingsController.selectedImagePath;

  UserPersonalDetail get profile => _settingsController.personalDetail.value;
  List<String> get genderOptions => _settingsController.genderOptions;
  List<String> get unitSystems => _settingsController.unitSystems;
  List<String> get activityLevels => _settingsController.activityLevels;
  String get heightFieldLabel =>
      _measurementController.heightFieldLabelFor(selectedUnitSystem.value);
  String get weightFieldLabel =>
      _measurementController.weightFieldLabelFor(selectedUnitSystem.value);

  @override
  void onInit() {
    super.onInit();
    fullNameController = TextEditingController();
    ageController = TextEditingController();
    heightController = TextEditingController();
    weightController = TextEditingController();
    primaryGoalController = TextEditingController();
    bodyFatController = TextEditingController();
    locationController = TextEditingController();
    zipcodeController = TextEditingController();
    dailyStepsController = TextEditingController();
    workoutPerWeekController = TextEditingController();
    sleepHoursController = TextEditingController();
    waterConsumptionController = TextEditingController();
    currentMedicationController = TextEditingController();

    fullNameFocus = FocusNode();
    ageFocus = FocusNode();
    heightFocus = FocusNode();
    weightFocus = FocusNode();
    primaryGoalFocus = FocusNode();
    bodyFatFocus = FocusNode();
    locationFocus = FocusNode();
    zipcodeFocus = FocusNode();
    dailyStepsFocus = FocusNode();
    workoutPerWeekFocus = FocusNode();
    sleepHoursFocus = FocusNode();
    waterConsumptionFocus = FocusNode();
    currentMedicationFocus = FocusNode();

    selectedUnitSystem.value = _measurementController.currentSystem;
    _hydrateFromProfile(profile);
    _profileWorker = ever<UserPersonalDetail>(
      _settingsController.personalDetail,
      _hydrateFromProfile,
    );
  }

  void pickImage() {
    _settingsController.pickImage();
  }

  void setGender(String value) {
    selectedGender.value = value;
  }

  void setUnitSystem(String value) {
    final String previousSystem = selectedUnitSystem.value;
    if (previousSystem == value) {
      return;
    }

    _setControllerValue(
      heightController,
      _measurementController.convertDisplayedHeight(
        heightController.text.trim(),
        fromSystem: previousSystem,
        toSystem: value,
      ),
      heightFocus,
    );
    _setControllerValue(
      weightController,
      _measurementController.convertDisplayedWeight(
        weightController.text.trim(),
        fromSystem: previousSystem,
        toSystem: value,
      ),
      weightFocus,
    );

    selectedUnitSystem.value = value;
    _settingsController.setUnitSystem(value);
  }

  void setActivityLevel(String value) {
    selectedActivityLevel.value = value;
  }

  void setSmokingStatus(String? value) {
    selectedSmokingStatus.value = value;
  }

  void setAlcoholConsumption(String? value) {
    selectedAlcoholConsumption.value = value;
  }

  void setStrengthTraining(String? value) {
    selectedStrengthTraining.value = value;
  }

  void setDietQuality(String? value) {
    selectedDietQuality.value = value;
  }

  void setFastFoodFrequency(String? value) {
    selectedFastFoodFrequency.value = value;
  }

  void setStressLevel(String? value) {
    selectedStressLevel.value = value;
  }

  void toggleGoal(String title) {
    if (selectedGoalTitles.contains(title)) {
      selectedGoalTitles.clear();
    } else {
      selectedGoalTitles
        ..clear()
        ..add(title);
    }
    selectedGoalTitles.refresh();
  }

  void toggleMedicalCondition(String title) {
    if (selectedMedicalConditions.contains(title)) {
      selectedMedicalConditions.remove(title);
    } else {
      selectedMedicalConditions.add(title);
    }
    selectedMedicalConditions.refresh();
  }

  List<String> optionsWithCurrent(List<String> base, String? currentValue) {
    final List<String> values = List<String>.from(base);
    final String current = (currentValue ?? '').trim();
    if (current.isEmpty) {
      return values;
    }

    final bool alreadyExists = values.any(
      (String item) => _normalizeOption(item) == _normalizeOption(current),
    );
    if (!alreadyExists) {
      values.insert(0, current);
    }
    return values;
  }

  Future<void> saveProfile() async {
    final double? metricHeight = _measurementController.heightToMetricValue(
      heightController.text.trim(),
      system: selectedUnitSystem.value,
    );
    final double? metricWeight = _measurementController.weightToMetricValue(
      weightController.text.trim(),
      system: selectedUnitSystem.value,
    );

    final bool success = await _settingsController.saveProfile(
      fullName: fullNameController.text.trim(),
      age: ageController.text.trim(),
      gender: selectedGender.value,
      heightCm: metricHeight == null
          ? heightController.text.trim()
          : metricHeight.toString(),
      weightKg: metricWeight == null
          ? weightController.text.trim()
          : metricWeight.toString(),
      primaryGoal: primaryGoalController.text.trim(),
      activityLevel: selectedActivityLevel.value,
      unitSystem: selectedUnitSystem.value,
      bodyFat: bodyFatController.text.trim(),
      location: locationController.text.trim(),
      zipcode: zipcodeController.text.trim(),
      smokingStatus: _yesNoFlag(selectedSmokingStatus.value),
      alcoholConsumption: _yesNoFlag(selectedAlcoholConsumption.value),
      stressLevel: int.tryParse((selectedStressLevel.value ?? '').trim()),
      dailyStep: int.tryParse(dailyStepsController.text.trim()),
      sleepHour: double.tryParse(sleepHoursController.text.trim()),
      waterConsumptionWeek: waterConsumptionController.text.trim(),
      overallDietQuality: selectedDietQuality.value,
      fastFoodFrequency: selectedFastFoodFrequency.value,
      strengthTrainingWeek: selectedStrengthTraining.value,
      workoutWeek: workoutPerWeekController.text.trim(),
      isAthletic: _goalFlag('Athletic'),
      toned: _goalFlag('Toned'),
      lean: _goalFlag('Lean'),
      muscular: _goalFlag('Muscular'),
      curvyFit: _goalFlag('Curvy-Fit'),
      diabetes: _conditionFlag('Diabetes'),
      highBloodPressure: _conditionFlag('High Blood Pressure'),
      highCholesterol: _conditionFlag('High Cholesterol'),
      heartDisease: _conditionFlag('Heart Disease'),
      asthma: _conditionFlag('Asthma'),
      athritis: _conditionFlag('Arthritis'),
      depression: _conditionFlag('Depression'),
      anxiety: _conditionFlag('Anxiety'),
      sleepApnea: _conditionFlag('Sleep Apnea'),
      thyroidIssue: _conditionFlag('Thyroid Issues'),
      currentMedication: currentMedicationController.text.trim(),
    );

    if (success) {
      EasyLoading.showSuccess('Your profile has been updated.');
      Get.back();
      return;
    }

    EasyLoading.showError(
      'We could not update your profile right now. Please try again.',
    );
  }

  void _hydrateFromProfile(UserPersonalDetail currentProfile) {
    final String resolvedSystem = currentProfile.unitSystem.isEmpty
        ? _measurementController.currentSystem
        : currentProfile.unitSystem;
    selectedUnitSystem.value = resolvedSystem;
    _measurementController.setSystem(resolvedSystem);

    _setControllerValue(
        fullNameController, currentProfile.fullName, fullNameFocus);
    _setControllerValue(ageController, currentProfile.age, ageFocus);
    _setControllerValue(
      heightController,
      _measurementController.displayHeightFromMetric(
        currentProfile.heightCm,
        system: resolvedSystem,
      ),
      heightFocus,
    );
    _setControllerValue(
      weightController,
      _measurementController.displayWeightFromMetric(
        currentProfile.weightKg,
        system: resolvedSystem,
      ),
      weightFocus,
    );
    _setControllerValue(
      primaryGoalController,
      currentProfile.primaryGoal,
      primaryGoalFocus,
    );
    _setControllerValue(
      bodyFatController,
      currentProfile.bodyFat ?? '',
      bodyFatFocus,
    );
    _setControllerValue(
      locationController,
      currentProfile.location ?? '',
      locationFocus,
    );
    _setControllerValue(
      zipcodeController,
      currentProfile.zipcode ?? '',
      zipcodeFocus,
    );
    _setControllerValue(
      dailyStepsController,
      currentProfile.dailyStep?.toString() ?? '',
      dailyStepsFocus,
    );
    _setControllerValue(
      workoutPerWeekController,
      currentProfile.workoutWeek ?? '',
      workoutPerWeekFocus,
    );
    _setControllerValue(
      sleepHoursController,
      currentProfile.sleepHour == null || currentProfile.sleepHour == 0
          ? ''
          : currentProfile.sleepHour.toString(),
      sleepHoursFocus,
    );
    _setControllerValue(
      waterConsumptionController,
      currentProfile.waterConsumptionWeek ?? '',
      waterConsumptionFocus,
    );
    _setControllerValue(
      currentMedicationController,
      currentProfile.currentMedication ?? '',
      currentMedicationFocus,
    );

    selectedGender.value = currentProfile.gender.isEmpty
        ? selectedGender.value
        : currentProfile.gender;
    selectedActivityLevel.value = currentProfile.activityLevel.isEmpty
        ? selectedActivityLevel.value
        : currentProfile.activityLevel;
    selectedSmokingStatus.value = _yesNoLabel(currentProfile.smokingStatus);
    selectedAlcoholConsumption.value =
        _yesNoLabel(currentProfile.alcoholConsumption);
    selectedStrengthTraining.value = _matchOption(
      currentProfile.strengthTrainingWeek,
      strengthTrainingOptions,
    );
    selectedDietQuality.value = _matchOption(
      currentProfile.overallDietQuality,
      dietQualityOptions,
    );
    selectedFastFoodFrequency.value = _matchOption(
      currentProfile.fastFoodFrequency,
      fastFoodOptions,
    );
    selectedStressLevel.value = _matchOption(
      currentProfile.stressLevel?.toString(),
      stressLevelOptions,
    );

    selectedGoalTitles
      ..clear()
      ..addAll(_goalTitlesFromProfile(currentProfile))
      ..refresh();

    selectedMedicalConditions
      ..clear()
      ..addAll(
        medicalChoices
            .where(
              (UserProfileMedicalChoice choice) =>
                  _isMedicalChoiceSelected(currentProfile, choice.title),
            )
            .map((UserProfileMedicalChoice choice) => choice.title),
      )
      ..refresh();
  }

  void _setControllerValue(
    TextEditingController controller,
    String value,
    FocusNode focusNode,
  ) {
    if (focusNode.hasFocus || controller.text == value) {
      return;
    }
    controller.text = value;
  }

  String? _yesNoLabel(int? value) {
    if (value == null) {
      return null;
    }
    return value == 1 ? 'Yes' : 'No';
  }

  int? _yesNoFlag(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return value.trim().toLowerCase() == 'yes' ? 1 : 0;
  }

  String? _matchOption(String? value, List<String> options) {
    final String raw = (value ?? '').trim();
    if (raw.isEmpty) {
      return null;
    }
    for (final String option in options) {
      if (_normalizeOption(option) == _normalizeOption(raw)) {
        return option;
      }
    }
    return raw;
  }

  String _normalizeOption(String value) {
    return value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
  }

  Set<String> _goalTitlesFromProfile(UserPersonalDetail currentProfile) {
    final Set<String> goals = <String>{};
    if ((currentProfile.isAthletic ?? 0) == 1) {
      goals.add('Athletic');
    }
    if ((currentProfile.lean ?? 0) == 1) {
      goals.add('Lean');
    }
    if ((currentProfile.curvyFit ?? 0) == 1) {
      goals.add('Curvy-Fit');
    }
    if ((currentProfile.toned ?? 0) == 1) {
      goals.add('Toned');
    }
    if ((currentProfile.muscular ?? 0) == 1) {
      goals.add('Muscular');
    }
    return goals;
  }

  bool _isMedicalChoiceSelected(
      UserPersonalDetail currentProfile, String title) {
    switch (title) {
      case 'Diabetes':
        return (currentProfile.diabetes ?? 0) == 1;
      case 'Heart Disease':
        return (currentProfile.heartDisease ?? 0) == 1;
      case 'High Blood Pressure':
        return (currentProfile.highBloodPressure ?? 0) == 1;
      case 'High Cholesterol':
        return (currentProfile.highCholesterol ?? 0) == 1;
      case 'Asthma':
        return (currentProfile.asthma ?? 0) == 1;
      case 'Arthritis':
        return (currentProfile.athritis ?? 0) == 1;
      case 'Depression':
        return (currentProfile.depression ?? 0) == 1;
      case 'Anxiety':
        return (currentProfile.anxiety ?? 0) == 1;
      case 'Sleep Apnea':
        return (currentProfile.sleepApnea ?? 0) == 1;
      case 'Thyroid Issues':
        return (currentProfile.thyroidIssue ?? 0) == 1;
      default:
        return false;
    }
  }

  int _goalFlag(String title) => selectedGoalTitles.contains(title) ? 1 : 0;

  int _conditionFlag(String title) =>
      selectedMedicalConditions.contains(title) ? 1 : 0;

  @override
  void onClose() {
    _profileWorker?.dispose();
    fullNameController.dispose();
    ageController.dispose();
    heightController.dispose();
    weightController.dispose();
    primaryGoalController.dispose();
    bodyFatController.dispose();
    locationController.dispose();
    zipcodeController.dispose();
    dailyStepsController.dispose();
    workoutPerWeekController.dispose();
    sleepHoursController.dispose();
    waterConsumptionController.dispose();
    currentMedicationController.dispose();

    fullNameFocus.dispose();
    ageFocus.dispose();
    heightFocus.dispose();
    weightFocus.dispose();
    primaryGoalFocus.dispose();
    bodyFatFocus.dispose();
    locationFocus.dispose();
    zipcodeFocus.dispose();
    dailyStepsFocus.dispose();
    workoutPerWeekFocus.dispose();
    sleepHoursFocus.dispose();
    waterConsumptionFocus.dispose();
    currentMedicationFocus.dispose();
    super.onClose();
  }
}
