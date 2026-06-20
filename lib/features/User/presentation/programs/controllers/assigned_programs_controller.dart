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
      programs.assignAll(fetched);
      debugPrint('AssignedProgramsController: Successfully loaded ${fetched.length} live assigned programs.');
    } catch (e) {
      debugPrint('AssignedProgramsController Error: $e.');
      errorMessage.value = e.toString().replaceFirst('Exception: ', '').trim();
      programs.clear();
    } finally {
      isLoading.value = false;
      debugPrint('AssignedProgramsController: Finished fetch operation. Programs count = ${programs.length}');
    }
  }
}
