import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_set_delete_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/services/program_set_delete_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_sets_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/services/program_sets_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

export 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_sets_model.dart';

class ProgramStat {
  final String title;
  final String subtitle;
  final int value;
  final IconData icon;

  const ProgramStat({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.icon,
  });
}

class ProgramsController extends GetxController {
  ProgramsController({
    ProgramSetsService? programSetsService,
    ProgramSetDeleteService? programSetDeleteService,
  })  : _programSetsService = programSetsService ?? ProgramSetsService(),
        _programSetDeleteService =
            programSetDeleteService ?? ProgramSetDeleteService();

  final ProgramSetsService _programSetsService;
  final ProgramSetDeleteService _programSetDeleteService;

  final RxList<ProgramModel> programs = <ProgramModel>[].obs;
  final RxList<ProgramStat> stats = <ProgramStat>[].obs;
  final RxString searchQuery = ''.obs;
  final RxString statusFilter = 'All Programs'.obs;
  final RxString sortOption = 'Most Recent'.obs;
  final RxBool isLoadingPrograms = false.obs;
  final RxBool isDeletingProgram = false.obs;
  final RxnInt deletingProgramId = RxnInt();
  final RxString programsError = ''.obs;

  final RxString programName = ''.obs;
  final RxString duration = '12 Weeks'.obs;
  final RxString primaryGoal = 'Fat Loss'.obs;
  final RxString intensity = 'Moderate'.obs;
  final RxList<String> habitFocusAreas = <String>[].obs;
  final RxString programFocus = 'Weight Loss'.obs;
  final RxString calories = ''.obs;
  final RxString protein = ''.obs;
  final RxString carbs = ''.obs;
  final RxString fat = ''.obs;
  final RxList<String> supplements = <String>[].obs;

  static const List<String> statusOptions = <String>[
    'All Programs',
    'Active',
    'Draft',
  ];

  static const List<String> sortOptions = <String>[
    'Most Recent',
    'Least Recent',
    'Name (A-Z)',
    'Name (Z-A)',
  ];

  static const List<String> durationOptions = <String>[
    '1 Weeks',
    '2 Weeks',
    '3 Weeks',
    '4 Weeks',
    '8 Weeks',
    '12 Weeks',
    '16 Weeks',
  ];

  static const List<String> goalOptions = <String>[
    'Fat Loss',
    'Muscle Gain',
    'Performance',
    'Recovery',
    'Wellness',
  ];

  static const List<String> intensityOptions = <String>[
    'Low',
    'Moderate',
    'High',
  ];

  static const List<String> habitFocusOptions = <String>[
    'Sleep',
    'Nutrition',
    'Activity',
    'Stress',
    'Hydration',
  ];

  static const List<String> programFocusOptions = <String>[
    'Weight Loss',
    'Performance Improvement',
    'Body Composition',
    'Energy & Recovery',
    'Overall Health Improvement',
  ];

  static const List<String> caloriesOptions = <String>[
    'E.G. 2000-2200',
    'E.G. 1800-2000',
    'E.G. 2200-2400',
  ];

  static const List<String> proteinOptions = <String>[
    'E.G. 120',
    'E.G. 140',
    'E.G. 160',
  ];

  static const List<String> carbsOptions = <String>[
    'E.G. 180',
    'E.G. 200',
    'E.G. 220',
  ];

  static const List<String> fatOptions = <String>[
    'E.G. 60',
    'E.G. 70',
    'E.G. 80',
  ];

  static const List<String> supplementOptions = <String>[
    'Protein',
    'Creatine',
    'Multivitamin',
    'Omega-3',
  ];

  @override
  void onInit() {
    super.onInit();
    _recalculateStats();
    fetchPrograms();
  }

  Future<void> fetchPrograms() async {
    if (isLoadingPrograms.value) {
      return;
    }

    isLoadingPrograms.value = true;
    programsError.value = '';

    try {
      final ProgramSetsResponseModel response =
          await _programSetsService.fetchProgramSets();
      programs.assignAll(response.items);
      _recalculateStats();
    } catch (e) {
      programsError.value = _normalizeErrorMessage(e);
      programs.clear();
      _recalculateStats();
    } finally {
      isLoadingPrograms.value = false;
    }
  }

  Future<bool> deleteProgram(ProgramModel program) async {
    if (isDeletingProgram.value) {
      return false;
    }

    if (program.id <= 0) {
      _showError('Program id not found');
      return false;
    }

    isDeletingProgram.value = true;
    deletingProgramId.value = program.id;

    try {
      final ProgramSetDeleteResponseModel response =
          await _programSetDeleteService.deleteProgramSet(program.id);

      programs.removeWhere((ProgramModel item) => item.id == program.id);
      _recalculateStats();
      await fetchPrograms();

      _showSuccess(
        response.message.isEmpty
            ? 'Program deleted successfully'
            : response.message,
      );
      return true;
    } catch (e) {
      _showError(_normalizeErrorMessage(e));
      return false;
    } finally {
      isDeletingProgram.value = false;
      deletingProgramId.value = null;
    }
  }

  List<ProgramModel> get filteredPrograms {
    final String query = searchQuery.value.toLowerCase();
    final String selectedStatus = statusFilter.value.toLowerCase();

    final List<ProgramModel> filtered = programs.where((ProgramModel program) {
      final bool matchesQuery =
          query.isEmpty || program.name.toLowerCase().contains(query);
      final bool matchesStatus = selectedStatus == 'all programs' ||
          program.status.toLowerCase() == selectedStatus;
      return matchesQuery && matchesStatus;
    }).toList();

    filtered.sort((ProgramModel a, ProgramModel b) {
      switch (sortOption.value) {
        case 'Least Recent':
          return a.updatedAt.compareTo(b.updatedAt);
        case 'Name (A-Z)':
          return a.name.compareTo(b.name);
        case 'Name (Z-A)':
          return b.name.compareTo(a.name);
        case 'Most Recent':
        default:
          return b.updatedAt.compareTo(a.updatedAt);
      }
    });

    return filtered;
  }

  void _recalculateStats() {
    final int activeCount = programs
        .where((ProgramModel p) => p.status.toLowerCase() == 'active')
        .length;
    final int draftCount = programs
        .where((ProgramModel p) => p.status.toLowerCase() == 'draft')
        .length;
    final int totalClients = programs.fold<int>(
      0,
      (int sum, ProgramModel p) => sum + p.clientsCount,
    );

    stats.assignAll(<ProgramStat>[
      ProgramStat(
        title: 'Active Programs',
        subtitle: 'Currently assigned to clients',
        value: activeCount,
        icon: LucideIcons.activitySquare,
      ),
      ProgramStat(
        title: 'Draft',
        subtitle: 'Not yet assigned',
        value: draftCount,
        icon: LucideIcons.fileText,
      ),
      ProgramStat(
        title: 'Clients in Programs',
        subtitle: 'Active Participants',
        value: totalClients,
        icon: LucideIcons.users,
      ),
    ]);
  }

  void updateSearch(String value) {
    searchQuery.value = value;
  }

  void updateStatus(String value) {
    statusFilter.value = value;
  }

  void updateSort(String value) {
    sortOption.value = value;
  }

  void updateProgramName(String value) {
    programName.value = value;
  }

  void updateDuration(String value) {
    duration.value = value;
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

  void updateCalories(String value) {
    calories.value = value;
  }

  void updateProtein(String value) {
    protein.value = value;
  }

  void updateCarbs(String value) {
    carbs.value = value;
  }

  void updateFat(String value) {
    fat.value = value;
  }

  void toggleSupplement(String value) {
    if (supplements.contains(value)) {
      supplements.remove(value);
    } else {
      supplements.add(value);
    }
  }

  String _normalizeErrorMessage(Object error) {
    final String raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw;
  }

  void _showError(String message) {
    Get.snackbar('Error', message, snackPosition: SnackPosition.BOTTOM);
  }

  void _showSuccess(String message) {
    Get.snackbar('Success', message, snackPosition: SnackPosition.BOTTOM);
  }

  @override
  void onClose() {
    super.onClose();
  }
}
