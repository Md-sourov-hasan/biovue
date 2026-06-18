import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_set_details_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_sets_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/services/program_set_details_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/presentation/program_edit.dart';
import 'package:get/get.dart';

class ProgramDetailsController extends GetxController {
  ProgramDetailsController({
    required int programSetId,
    required ProgramModel initialProgram,
    ProgramSetDetailsService? programSetDetailsService,
  })  : initialProgram = initialProgram,
        programSetId = programSetId > 0 ? programSetId : initialProgram.id,
        _programSetDetailsService =
            programSetDetailsService ?? ProgramSetDetailsService();

  final int programSetId;
  final ProgramModel initialProgram;
  final ProgramSetDetailsService _programSetDetailsService;

  final Rxn<ProgramSetDetailsModel> programDetails =
      Rxn<ProgramSetDetailsModel>();
  final RxBool isLoading = false.obs;
  final RxString loadError = ''.obs;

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

    if (programSetId <= 0) {
      loadError.value = 'Program set id not found.';
      programDetails.value = null;
      return;
    }

    isLoading.value = true;
    loadError.value = '';

    try {
      final ProgramSetDetailsResponseModel response =
          await _programSetDetailsService.fetchProgramSetDetails(programSetId);

      if (response.item == null) {
        programDetails.value = null;
        loadError.value = response.message.isNotEmpty
            ? response.message
            : 'Program details not found.';
        return;
      }

      programDetails.value = response.item;
    } catch (error) {
      loadError.value = _normalizeErrorMessage(error);
      if (!hasLoadedProgram) {
        programDetails.value = null;
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> openProgramEdit() async {
    await Get.to(
      () => ProgramEdit(
        program: _editableProgram,
      ),
    );

    await fetchProgramDetails();
  }

  ProgramModel get _editableProgram {
    final ProgramSetDetailsModel? details = programDetails.value;
    if (details == null) {
      return initialProgram;
    }

    return ProgramModel(
      id: details.id > 0 ? details.id : initialProgram.id,
      name: details.name.isNotEmpty ? details.name : initialProgram.name,
      goal: details.primaryGoal.isNotEmpty
          ? details.primaryGoal
          : initialProgram.goal,
      intensity: details.targetIntensity.isNotEmpty
          ? details.targetIntensity
          : initialProgram.intensity,
      clientsCount:
          details.clientsCount > 0 ? details.clientsCount : initialProgram.clientsCount,
      status: details.status.isNotEmpty ? details.status : initialProgram.status,
      updatedAt: initialProgram.updatedAt,
    );
  }

  String _normalizeErrorMessage(Object error) {
    final String raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw.trim();
  }
}
