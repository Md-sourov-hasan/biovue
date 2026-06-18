import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_set_create_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/services/program_set_create_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/controllers/programs_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProgramCreateController extends GetxController {
  ProgramCreateController({ProgramSetCreateService? programSetCreateService})
      : _programSetCreateService =
            programSetCreateService ?? ProgramSetCreateService();

  final ProgramSetCreateService _programSetCreateService;

  final List<String> durationOptions = <String>[
    '1 Weeks',
    '2 Weeks',
    '3 Weeks',
    '4 Weeks',
    '8 Weeks',
    '12 Weeks',
    '16 Weeks',
  ];

  final List<String> goalOptions = <String>[
    'Fat Loss',
    'Muscle Gain',
    'Performance',
    'Recovery',
    'Wellness',
  ];

  final List<String> intensityOptions = <String>[
    'Low',
    'Moderate',
    'High',
  ];

  final List<String> habitFocusOptions = <String>[
    'Sleep',
    'Nutrition',
    'Activity',
    'Stress',
    'Hydration',
  ];

  final List<String> programFocusOptions = <String>[
    'Weight Loss',
    'Performance Improvement',
    'Body Composition',
    'Energy & Recovery',
    'Overall Health Improvement',
  ];

  final List<String> focusAreaOptions = <String>[
    'Arms',
    'Legs',
    'Core',
    'Back',
    'Chest',
  ];

  final List<String> habitFocusDetailOptions = <String>[
    'Daily Walk',
    'Drink Water',
    'Sleep On Time',
    'Meal Prep',
    'Stretching',
  ];

  final List<String> supplementItemOptions = <String>[
    'Whey Protein',
    'Casein',
    'BCAA',
    'Fish Oil',
    'Vitamin D',
  ];

  final TextEditingController nameController = TextEditingController();

  final RxInt duration = 0.obs;
  final RxString durationValue = ''.obs;
  final RxString primaryGoal = ''.obs;
  final RxString intensity = ''.obs;
  final RxList<String> habitFocusAreas = <String>[].obs;
  final RxString programFocus = ''.obs;
  final RxList<String> focusAreas = <String>[].obs;
  final RxList<String> habitFocus = <String>[].obs;

  final RxInt calories = 0.obs;
  final RxInt protein = 0.obs;
  final RxInt carbs = 0.obs;
  final RxInt fat = 0.obs;

  final RxList<String> supplementItems = <String>[].obs;

  final RxBool isSubmitting = false.obs;
  final RxString submitError = ''.obs;
  final RxnInt createdProgramId = RxnInt();

  void updateDuration(String value) {
    final int weeks = int.tryParse(value.split(' ').first) ?? 0;
    duration.value = weeks * 7;
    durationValue.value = value;
  }

  void updatePrimaryGoal(String value) {
    primaryGoal.value = value;
  }

  void updateIntensity(String value) {
    intensity.value = value;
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

  void updateProgramFocus(String value) {
    programFocus.value = value;
  }

  void toggleFocusArea(String value) {
    if (focusAreas.contains(value)) {
      focusAreas.remove(value);
      return;
    }
    if (focusAreas.length >= 3) {
      return;
    }
    focusAreas.add(value);
  }

  void toggleHabitFocusDetail(String value) {
    if (habitFocus.contains(value)) {
      habitFocus.remove(value);
      return;
    }
    if (habitFocus.length >= 3) {
      return;
    }
    habitFocus.add(value);
  }

  void updateCalories(int value) {
    calories.value = value;
  }

  void updateProtein(int value) {
    protein.value = value;
  }

  void updateCarbs(int value) {
    carbs.value = value;
  }

  void updateFat(int value) {
    fat.value = value;
  }

  void toggleSupplementItem(String value) {
    if (supplementItems.contains(value)) {
      supplementItems.remove(value);
    } else {
      supplementItems.add(value);
    }
  }

  bool validateStep1() {
    if (nameController.text.trim().isEmpty) {
      _showInfo('Program name is required');
      return false;
    }
    if (duration.value <= 0) {
      _showInfo('Please select duration');
      return false;
    }
    if (primaryGoal.value.isEmpty) {
      _showInfo('Please select primary goal');
      return false;
    }
    if (intensity.value.isEmpty) {
      _showInfo('Please select intensity');
      return false;
    }
    return true;
  }

  bool validateStep2() {
    if (programFocus.value.isEmpty) {
      _showInfo('Please select program focus');
      return false;
    }
    return true;
  }

  Future<bool> submitProgram() async {
    if (isSubmitting.value) {
      return false;
    }

    submitError.value = '';

    if (!validateStep1() || !validateStep2()) {
      return false;
    }

    createdProgramId.value = null;

    final ProgramSetCreateRequestModel request = ProgramSetCreateRequestModel(
      name: nameController.text.trim(),
      duration: duration.value,
      primaryGoal: primaryGoal.value,
      targetIntensity: intensity.value.trim(),
      habitFocusAreas: habitFocusAreas.toList(),
      programFocus: programFocus.value.isEmpty
          ? <String>[]
          : <String>[programFocus.value],
      focusAreas: focusAreas.toList(),
      habitFocus: habitFocus.toList(),
      calories: calories.value,
      protein: protein.value,
      carbs: carbs.value,
      fat: fat.value,
      supplementRecommendation: const <String>[],
      supplement: supplementItems.toList(),
    );

    isSubmitting.value = true;

    try {
      final ProgramSetCreateResponseModel response =
          await _programSetCreateService.createProgramSet(request);

      createdProgramId.value = response.programId;

      if (Get.isRegistered<ProgramsController>()) {
        final ProgramsController programsController =
            Get.find<ProgramsController>();
        await programsController.fetchPrograms();
        createdProgramId.value ??=
            _resolveCreatedProgramId(programsController.programs, request.name);
      }

      _showSuccess(
        response.message.isEmpty
            ? 'Program created successfully'
            : response.message,
      );
      return true;
    } catch (e) {
      submitError.value = _normalizeErrorMessage(e);
      _showError(submitError.value);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  String _normalizeErrorMessage(Object error) {
    final String raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw;
  }

  int? _resolveCreatedProgramId(List<ProgramModel> programs, String programName) {
    final String normalizedName = programName.trim().toLowerCase();
    if (normalizedName.isEmpty) {
      return null;
    }

    final List<ProgramModel> matches = programs
        .where(
          (ProgramModel program) =>
              program.id > 0 &&
              program.name.trim().toLowerCase() == normalizedName,
        )
        .toList()
      ..sort((ProgramModel a, ProgramModel b) {
        return b.updatedAt.compareTo(a.updatedAt);
      });

    if (matches.isEmpty) {
      return null;
    }

    return matches.first.id;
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
    super.onClose();
  }
}
