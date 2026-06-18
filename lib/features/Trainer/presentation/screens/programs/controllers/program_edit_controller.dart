import 'package:biovue/features/Trainer/presentation/screens/programs/controllers/programs_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_set_details_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_set_update_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/services/program_set_details_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/services/program_set_update_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VisibilityControl {
  VisibilityControl({
    required this.label,
    required this.payloadKey,
    bool enabled = true,
  }) : enabled = enabled.obs;

  final String label;
  final String payloadKey;
  final RxBool enabled;
}

class ProgramEditController extends GetxController {
  ProgramEditController({
    required int programSetId,
    this.initialProgram,
    ProgramSetDetailsService? programSetDetailsService,
    ProgramSetUpdateService? programSetUpdateService,
  })  : programSetId = programSetId > 0 ? programSetId : 1,
        _programSetDetailsService =
            programSetDetailsService ?? ProgramSetDetailsService(),
        _programSetUpdateService =
            programSetUpdateService ?? ProgramSetUpdateService() {
    _seedInitialProgram();
  }

  static const List<String> _baseDurationOptions = <String>[
    '1 Week',
    '2 Weeks',
    '3 Weeks',
    '4 Weeks',
    '6 Weeks',
    '8 Weeks',
    '12 Weeks',
    '16 Weeks',
  ];

  static const List<String> _baseGoalOptions = <String>[
    'Fat Loss',
    'Muscle Gain',
    'Performance',
    'Recovery',
    'Wellness',
  ];

  static const List<String> _baseIntensityOptions = <String>[
    'Low',
    'Moderate',
    'High',
  ];

  static const List<String> _baseWeeklyActivityOptions = <String>[
    '2-3 sessions/week',
    '3-4 sessions/week',
    '4-5 sessions/week',
    '5-6 sessions/week',
  ];

  static const List<String> _baseHabitFocusOptions = <String>[
    'Sleep',
    'Nutrition',
    'Activity',
    'Stress',
    'Hydration',
  ];

  static const List<String> _baseCaloriesOptions = <String>[
    '1800',
    '2000',
    '2200',
    '2400',
  ];

  static const List<String> _baseProteinOptions = <String>[
    '120',
    '140',
    '160',
    '180',
  ];

  static const List<String> _baseCarbsOptions = <String>[
    '160',
    '180',
    '200',
    '220',
  ];

  static const List<String> _baseFatOptions = <String>[
    '50',
    '60',
    '70',
    '80',
  ];

  static const List<String> _baseSupplementOptions = <String>[
    'Protein',
    'Creatine',
    'Multivitamin',
    'Omega-3',
    'Electrolytes',
    'Vitamin D',
    'Magnesium',
  ];

  final int programSetId;
  final ProgramModel? initialProgram;
  final ProgramSetDetailsService _programSetDetailsService;
  final ProgramSetUpdateService _programSetUpdateService;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  final Rxn<ProgramSetDetailsModel> programDetails =
      Rxn<ProgramSetDetailsModel>();
  final RxString duration = ''.obs;
  final RxString primaryGoal = ''.obs;
  final RxString intensity = ''.obs;
  final RxString weeklyActivityTarget = ''.obs;
  final RxList<String> habitFocusAreas = <String>[].obs;
  final RxString calories = ''.obs;
  final RxString protein = ''.obs;
  final RxString carbs = ''.obs;
  final RxString fat = ''.obs;
  final RxList<String> supplements = <String>[].obs;
  final RxString description = ''.obs;

  final RxList<String> _programFocus = <String>[].obs;
  final RxList<String> _focusAreas = <String>[].obs;
  final RxList<String> _habitFocus = <String>[].obs;
  final RxList<String> _supplementRecommendations = <String>[].obs;

  final RxBool isLoading = false.obs;
  final RxString loadError = ''.obs;
  final RxBool isSubmitting = false.obs;
  final RxString submitError = ''.obs;

  late final List<VisibilityControl> visibilityControls = <VisibilityControl>[
    VisibilityControl(
      label: 'Show Program Goals To Client',
      payloadKey: 'show_program_goals',
      enabled: true,
    ),
    VisibilityControl(
      label: 'Show Wellness Targets',
      payloadKey: 'show_personal_targets',
      enabled: true,
    ),
    VisibilityControl(
      label: 'Show AI Insights',
      payloadKey: 'show_ai_insights',
      enabled: true,
    ),
    VisibilityControl(
      label: 'Show Progress Graphs',
      payloadKey: 'show_progress_graphs',
      enabled: true,
    ),
  ];

  List<String> get durationOptions =>
      _buildSingleSelectOptions(_baseDurationOptions, duration.value);

  List<String> get goalOptions =>
      _buildSingleSelectOptions(_baseGoalOptions, primaryGoal.value);

  List<String> get intensityOptions =>
      _buildSingleSelectOptions(_baseIntensityOptions, intensity.value);

  List<String> get weeklyActivityOptions => _buildSingleSelectOptions(
        _baseWeeklyActivityOptions,
        weeklyActivityTarget.value,
      );

  List<String> get habitFocusOptions =>
      _buildMultiSelectOptions(_baseHabitFocusOptions, habitFocusAreas);

  List<String> get caloriesOptions =>
      _buildSingleSelectOptions(_baseCaloriesOptions, calories.value);

  List<String> get proteinOptions =>
      _buildSingleSelectOptions(_baseProteinOptions, protein.value);

  List<String> get carbsOptions =>
      _buildSingleSelectOptions(_baseCarbsOptions, carbs.value);

  List<String> get fatOptions =>
      _buildSingleSelectOptions(_baseFatOptions, fat.value);

  List<String> get supplementOptions =>
      _buildMultiSelectOptions(_baseSupplementOptions, supplements);

  bool get hasLoadedProgram => programDetails.value != null;

  @override
  void onInit() {
    super.onInit();
    fetchProgramDetails();
  }

  Future<void> fetchProgramDetails() async {
    if (isLoading.value) {
      return;
    }

    isLoading.value = true;
    loadError.value = '';

    try {
      final ProgramSetDetailsResponseModel response =
          await _programSetDetailsService.fetchProgramSetDetails(programSetId);

      if (response.item == null) {
        loadError.value = response.message.isNotEmpty
            ? response.message
            : 'Program details not found.';
        return;
      }

      _applyFetchedProgram(response.item!);
    } catch (e) {
      loadError.value = _normalizeErrorMessage(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> submitProgramUpdate() async {
    if (isSubmitting.value) {
      return false;
    }

    submitError.value = '';

    if (!_validateForm()) {
      return false;
    }

    isSubmitting.value = true;

    try {
      final ProgramSetUpdateRequestModel request = ProgramSetUpdateRequestModel(
        name: nameController.text.trim(),
        duration: _resolveDurationInDays(duration.value),
        primaryGoal: primaryGoal.value.trim(),
        targetIntensity: intensity.value.trim(),
        weeklyTargets: _resolveWeeklyTargets(),
        habitFocusAreas: habitFocusAreas.toList(),
        programFocus: _programFocus.toList(),
        focusAreas: _focusAreas.toList(),
        habitFocus: _habitFocus.toList(),
        calories: _parseIntValue(calories.value),
        protein: _parseIntValue(protein.value),
        carbs: _parseIntValue(carbs.value),
        fat: _parseIntValue(fat.value),
        supplementRecommendation: _supplementRecommendations.toList(),
        supplement: supplements.toList(),
        notes: notesController.text.trim(),
        description:
            description.value.trim().isEmpty ? null : description.value.trim(),
        visibilitySettings: _buildVisibilityPayload(),
      );

      final response = await _programSetUpdateService.updateProgramSet(
        programSetId,
        request,
      );

      if (Get.isRegistered<ProgramsController>()) {
        await Get.find<ProgramsController>().fetchPrograms();
      }

      _showSuccess(
        response.message.isEmpty
            ? 'Program updated successfully'
            : response.message,
      );
      await fetchProgramDetails();
      return true;
    } catch (e) {
      submitError.value = _normalizeErrorMessage(e);
      _showError(submitError.value);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  void updateDuration(String value) {
    duration.value = _matchOption(durationOptions, value);
  }

  void updatePrimaryGoal(String value) {
    primaryGoal.value = _matchOption(goalOptions, value);
  }

  void updateIntensity(String value) {
    intensity.value = _matchOption(intensityOptions, value);
  }

  void updateWeeklyActivityTarget(String value) {
    weeklyActivityTarget.value = _matchOption(weeklyActivityOptions, value);
  }

  void toggleHabitFocus(String value) {
    if (habitFocusAreas.contains(value)) {
      habitFocusAreas.remove(value);
      return;
    }
    if (habitFocusAreas.length >= 3) {
      return;
    }
    habitFocusAreas.add(value);
  }

  void updateCalories(String value) {
    calories.value = value.trim();
  }

  void updateProtein(String value) {
    protein.value = value.trim();
  }

  void updateCarbs(String value) {
    carbs.value = value.trim();
  }

  void updateFat(String value) {
    fat.value = value.trim();
  }

  void toggleSupplement(String value) {
    if (supplements.contains(value)) {
      supplements.remove(value);
    } else {
      supplements.add(value);
    }
  }

  void _seedInitialProgram() {
    if (initialProgram == null) {
      return;
    }

    nameController.text = initialProgram!.name;
    primaryGoal.value = _matchOption(_baseGoalOptions, initialProgram!.goal);
    intensity.value = _matchOption(
      _baseIntensityOptions,
      initialProgram!.intensity,
    );
  }

  void _applyFetchedProgram(ProgramSetDetailsModel item) {
    programDetails.value = item;
    nameController.text = item.name;
    description.value = item.description;
    notesController.text = item.notes;
    duration.value = _matchOption(
      _baseDurationOptions,
      _durationLabelFromApi(item.duration),
    );
    primaryGoal.value = _matchOption(_baseGoalOptions, item.primaryGoal);
    intensity.value = _matchOption(
      _baseIntensityOptions,
      _formatTitleCase(item.targetIntensity),
    );
    weeklyActivityTarget.value = _matchOption(
      _baseWeeklyActivityOptions,
      item.weeklyTargets.isEmpty ? '' : item.weeklyTargets.first,
    );
    habitFocusAreas.assignAll(item.habitFocusAreas);
    calories.value = _numToText(item.calories);
    protein.value = _numToText(item.protein);
    carbs.value = _numToText(item.carbs);
    fat.value = _numToText(item.fat);
    supplements.assignAll(item.supplements);

    _programFocus.assignAll(item.programFocus);
    _focusAreas.assignAll(item.focusAreas);
    _habitFocus.assignAll(item.habitFocus);
    _supplementRecommendations.assignAll(item.supplementRecommendations);

    for (final VisibilityControl control in visibilityControls) {
      control.enabled.value =
          item.visibilitySettings[control.payloadKey] ?? true;
    }
  }

  bool _validateForm() {
    if (nameController.text.trim().isEmpty) {
      _showInfo('Program name is required');
      return false;
    }
    if (_resolveDurationInDays(duration.value) <= 0) {
      _showInfo('Please select duration');
      return false;
    }
    if (primaryGoal.value.trim().isEmpty) {
      _showInfo('Please select primary goal');
      return false;
    }
    if (intensity.value.trim().isEmpty) {
      _showInfo('Please select target intensity');
      return false;
    }
    return true;
  }

  List<String> _resolveWeeklyTargets() {
    final String selectedTarget = weeklyActivityTarget.value.trim();
    if (selectedTarget.isNotEmpty) {
      return <String>[selectedTarget];
    }

    final List<String> currentTargets =
        programDetails.value?.weeklyTargets ?? const <String>[];
    return currentTargets;
  }

  Map<String, bool> _buildVisibilityPayload() {
    final Map<String, bool> payload = <String, bool>{};

    for (final VisibilityControl control in visibilityControls) {
      payload[control.payloadKey] = control.enabled.value;
    }

    if (payload.containsKey('show_personal_targets')) {
      payload['show_wellness_targets'] =
          payload['show_personal_targets'] ?? true;
    }

    return payload;
  }

  List<String> _buildSingleSelectOptions(
    List<String> defaults,
    String selected,
  ) {
    final String normalizedSelected = selected.trim();
    if (normalizedSelected.isEmpty) {
      return defaults;
    }

    final bool exists = defaults.any(
      (String option) =>
          option.toLowerCase() == normalizedSelected.toLowerCase(),
    );

    if (exists) {
      return defaults;
    }

    return <String>[normalizedSelected, ...defaults];
  }

  List<String> _buildMultiSelectOptions(
    List<String> defaults,
    Iterable<String> selectedValues,
  ) {
    final List<String> merged = <String>[];

    for (final String value in selectedValues) {
      if (value.trim().isEmpty) {
        continue;
      }
      if (merged.any(
        (String option) => option.toLowerCase() == value.toLowerCase(),
      )) {
        continue;
      }
      merged.add(value);
    }

    for (final String value in defaults) {
      if (merged.any(
        (String option) => option.toLowerCase() == value.toLowerCase(),
      )) {
        continue;
      }
      merged.add(value);
    }

    return merged;
  }

  String _matchOption(List<String> options, String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      return '';
    }

    for (final String option in options) {
      if (option.toLowerCase() == trimmed.toLowerCase()) {
        return option;
      }
    }

    return trimmed;
  }

  String _durationLabelFromApi(int value) {
    if (value <= 0) {
      return '';
    }

    final int weeks =
        value <= 16 ? value : (value % 7 == 0 ? value ~/ 7 : value);

    if (weeks <= 0) {
      return '';
    }

    return '$weeks ${weeks == 1 ? 'Week' : 'Weeks'}';
  }

  int _resolveDurationInDays(String label) {
    final RegExpMatch? match = RegExp(r'\d+').firstMatch(label);
    final int durationValue = int.tryParse(match?.group(0) ?? '') ?? 0;

    if (durationValue <= 0) {
      return 0;
    }

    if (label.toLowerCase().contains('day')) {
      return durationValue;
    }

    return durationValue * 7;
  }

  int? _parseIntValue(String value) {
    final RegExpMatch? match = RegExp(r'\d+').firstMatch(value);
    if (match == null) {
      return null;
    }
    return int.tryParse(match.group(0) ?? '');
  }

  String _numToText(num? value) {
    if (value == null) {
      return '';
    }

    if (value is int) {
      return value.toString();
    }

    final double asDouble = value.toDouble();
    if (asDouble == asDouble.roundToDouble()) {
      return asDouble.toInt().toString();
    }

    return asDouble.toString();
  }

  String _formatTitleCase(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      return '';
    }

    return trimmed
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .map((String part) {
      final String lower = part.toLowerCase();
      return '${lower[0].toUpperCase()}${lower.substring(1)}';
    }).join(' ');
  }

  String _normalizeErrorMessage(Object error) {
    final String raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw;
  }

  void _showInfo(String message) {
    Get.snackbar('Info', message, snackPosition: SnackPosition.BOTTOM);
  }

  void _showError(String message) {
    Get.snackbar('Error', message, snackPosition: SnackPosition.BOTTOM);
  }

  void _showSuccess(String message) {
    Get.snackbar('Success', message, snackPosition: SnackPosition.BOTTOM);
  }

  @override
  void onClose() {
    nameController.dispose();
    notesController.dispose();
    super.onClose();
  }
}
