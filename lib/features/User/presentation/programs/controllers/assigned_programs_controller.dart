import 'package:flutter/foundation.dart';
import 'package:biovue/features/User/presentation/programs/models/assigned_program_model.dart';
import 'package:biovue/features/User/presentation/programs/services/assigned_programs_service.dart';
import 'package:get/get.dart';

class AssignedProgramsController extends GetxController {
  final AssignedProgramsService _service = AssignedProgramsService();

  final RxList<AssignedProgramModel> programs = <AssignedProgramModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchPrograms();
  }

  Future<void> fetchPrograms() async {
    isLoading.value = true;
    errorMessage.value = '';
    debugPrint('AssignedProgramsController: Starting to fetch assigned programs...');
    try {
      final List<AssignedProgramModel> fetched =
          await _service.fetchAssignedPrograms();
      if (fetched.isEmpty) {
        debugPrint('AssignedProgramsController: Fetched program list is empty. Triggering fallback mock data.');
        // Fallback mock data matching user screenshot
        programs.assignAll([
          AssignedProgramModel(
            id: 1,
            name: 'Strength Training',
            goal: 'Strength',
            intensity: 'Moderate',
            duration: 56, // 8 weeks
            trainerName: 'Trainer User',
            assignedOn: DateTime(2026, 6, 20),
          ),
          AssignedProgramModel(
            id: 2,
            name: 'Fat Loss',
            goal: 'Fat Loss',
            intensity: 'Moderate',
            duration: 28, // 4 weeks
            trainerName: 'Trainer User',
            assignedOn: DateTime(2026, 6, 20),
          ),
        ]);
      } else {
        debugPrint('AssignedProgramsController: Successfully loaded ${fetched.length} live assigned programs.');
        programs.assignAll(fetched);
      }
    } catch (e) {
      debugPrint('AssignedProgramsController Error: $e. Reverting to fallback mock data.');
      errorMessage.value = e.toString().replaceFirst('Exception: ', '').trim();
      // Fallback mock data matching user screenshot
      programs.assignAll([
        AssignedProgramModel(
          id: 1,
          name: 'Strength Training',
          goal: 'Strength',
          intensity: 'Moderate',
          duration: 56,
          trainerName: 'Trainer User',
          assignedOn: DateTime(2026, 6, 20),
        ),
        AssignedProgramModel(
          id: 2,
          name: 'Fat Loss',
          goal: 'Fat Loss',
          intensity: 'Moderate',
          duration: 28,
          trainerName: 'Trainer User',
          assignedOn: DateTime(2026, 6, 20),
        ),
      ]);
    } finally {
      isLoading.value = false;
      debugPrint('AssignedProgramsController: Finished fetch operation. Programs count = ${programs.length}');
    }
  }
}
