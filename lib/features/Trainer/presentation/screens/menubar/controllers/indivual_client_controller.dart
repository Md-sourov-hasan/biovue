import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/dashboard_metrics_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/client_card_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/goals_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/services/dashboard_metrics_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/services/client_card_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/services/goals_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/services/trainer_notes_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/view_all_clients_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/menubar/data/models/trainer_notes_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_set_details_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/services/program_set_details_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/program_sets_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/services/program_sets_service.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/models/assign_program_model.dart';
import 'package:biovue/features/Trainer/presentation/screens/programs/data/services/assign_program_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class IndivualClientController extends GetxController {
  IndivualClientController({
    DashboardMetricsService? dashboardMetricsService,
    GoalsService? goalsService,
    ClientCardService? clientCardService,
    TrainerNotesService? trainerNotesService,
    ProgramSetDetailsService? programSetDetailsService,
    ProgramSetsService? programSetsService,
    AssignProgramService? assignProgramService,
  })  : _dashboardMetricsService =
            dashboardMetricsService ?? DashboardMetricsService(),
        _goalsService = goalsService ?? GoalsService(),
        _clientCardService = clientCardService ?? ClientCardService(),
        _trainerNotesService = trainerNotesService ?? TrainerNotesService(),
        _programSetDetailsService =
            programSetDetailsService ?? ProgramSetDetailsService(),
        _programSetsService = programSetsService ?? ProgramSetsService(),
        _assignProgramService = assignProgramService ?? AssignProgramService();

  final DashboardMetricsService _dashboardMetricsService;
  final GoalsService _goalsService;
  final ClientCardService _clientCardService;
  final TrainerNotesService _trainerNotesService;
  final ProgramSetDetailsService _programSetDetailsService;
  final ProgramSetsService _programSetsService;
  final AssignProgramService _assignProgramService;

  final RxList<DashboardMetricModel> dashboardMetrics =
      <DashboardMetricModel>[].obs;
  final RxBool isLoadingDashboardMetrics = false.obs;
  final RxString dashboardMetricsError = ''.obs;
  final Rxn<ProgramSetDetailsModel> assignedProgram =
      Rxn<ProgramSetDetailsModel>();
  final RxBool isLoadingAssignedProgram = false.obs;
  final RxString assignedProgramError = ''.obs;
  final RxList<ProgramModel> availablePrograms = <ProgramModel>[].obs;
  final RxBool isLoadingPrograms = false.obs;
  final Rxn<ProgramModel> selectedProgramToAssign = Rxn<ProgramModel>();
  final RxBool isAssigningProgram = false.obs;
  final RxInt currentClientId = 0.obs;
  final RxInt currentProgramSetId = 0.obs;
  final RxString currentClientName = ''.obs;

  final RxList<SummaryCardData> clientSummaryCards = <SummaryCardData>[].obs;
  final Rx<SummaryCardData> clientProjectionUsage = const SummaryCardData(
          title: 'Projection Usage', value: '--', subtitle: '--')
      .obs;
  final RxBool isLoadingClientCard = false.obs;
  final RxString clientCardError = ''.obs;

  final TextEditingController targetWeightController = TextEditingController();
  final TextEditingController weeklyWorkoutGoalController =
      TextEditingController();
  final TextEditingController dailyStepsGoalController =
      TextEditingController();
  final TextEditingController sleepTargetHoursController =
      TextEditingController();
  final hydrationTargetController = TextEditingController();
  final TextEditingController trainerNoteController = TextEditingController();

  /// Supplement checkboxes for coach-set goals
  final RxList<String> selectedSupplements = <String>[].obs;

  static const List<String> supplementOptions = <String>[
    'Protein',
    'Multivitamin',
    'Creatine',
    'Omega-3',
    'Electrolytes',
    'Vitamin D',
    'Magnesium',
    'Other',
    'Amino Acids (BCAAs/Glutamine)',
    'Pre-Workout',
  ];

  final RxBool isSavingGoals = false.obs;
  final RxBool isLoadingGoals = false.obs;
  final RxString goalsSubmitError = ''.obs;
  final RxString goalsStartDate = ''.obs;
  final RxString goalsEndDate = ''.obs;
  final RxList<TrainerNote> trainerNotes = <TrainerNote>[].obs;
  final RxBool isLoadingTrainerNotes = false.obs;
  final RxBool isSavingTrainerNote = false.obs;
  final RxString trainerNotesError = ''.obs;
  final RxInt deletingNoteId = 0.obs;

  @override
  void onInit() {
    super.onInit();
  }

  Future<void> fetchDashboardMetrics() async {
    if (isLoadingDashboardMetrics.value) {
      return;
    }

    isLoadingDashboardMetrics.value = true;
    dashboardMetricsError.value = '';

    try {
      final DashboardMetricsResponseModel response =
          await _dashboardMetricsService
              .fetchDashboardMetrics(currentClientId.value);
      dashboardMetrics.assignAll(response.items);
    } catch (e) {
      dashboardMetricsError.value = _normalizeErrorMessage(e);
      dashboardMetrics.clear();
    } finally {
      isLoadingDashboardMetrics.value = false;
    }
  }

  void bindClient(ClientModel client) {
    final int resolvedProgramSetId = _resolveProgramSetId(client);
    final bool isSameClient = currentClientId.value == client.id &&
        currentClientName.value == client.name &&
        currentProgramSetId.value == resolvedProgramSetId;
    if (isSameClient) {
      return;
    }

    currentClientId.value = client.id;
    currentProgramSetId.value = resolvedProgramSetId;
    currentClientName.value = client.name;
    assignedProgram.value = null;
    assignedProgramError.value = '';
    targetWeightController.clear();
    weeklyWorkoutGoalController.clear();
    dailyStepsGoalController.clear();
    sleepTargetHoursController.clear();
    hydrationTargetController.clear();
    trainerNoteController.clear();
    isSavingGoals.value = false;
    isLoadingGoals.value = false;
    goalsSubmitError.value = '';
    goalsStartDate.value = '';
    goalsEndDate.value = '';
    trainerNotes.clear();
    isLoadingTrainerNotes.value = false;
    isSavingTrainerNote.value = false;
    trainerNotesError.value = '';
    clientSummaryCards.clear();
    clientProjectionUsage.value = client.projectionUsage;
    clientCardError.value = '';
    selectedSupplements.clear();
    deletingNoteId.value = 0;
    selectedProgramToAssign.value = null;
    fetchProgramSetDetails();
    fetchAvailablePrograms();
    fetchGoals();
    fetchTrainerNotes();
    fetchClientCard();
    fetchDashboardMetrics();
  }

  Future<void> fetchClientCard() async {
    if (isLoadingClientCard.value || currentClientId.value <= 0) {
      return;
    }

    isLoadingClientCard.value = true;
    clientCardError.value = '';

    try {
      final ClientCardResponseModel? response =
          await _clientCardService.fetchClientCard(currentClientId.value);
      final ClientCardDataModel? data = response?.data;
      if (data == null) {
        return;
      }

      clientSummaryCards.assignAll(data.toSummaryCards());
      clientProjectionUsage.value = data.toProjectionCard();
    } catch (e) {
      clientCardError.value = _normalizeErrorMessage(e);
    } finally {
      isLoadingClientCard.value = false;
    }
  }

  Future<void> fetchGoals() async {
    if (isLoadingGoals.value || currentClientId.value <= 0) {
      return;
    }

    isLoadingGoals.value = true;

    try {
      final GoalsResponseModel? response = await _goalsService.fetchGoals(
        currentClientId.value,
      );
      final GoalsDataModel? data = response?.data is GoalsDataModel
          ? response!.data as GoalsDataModel
          : null;

      if (data == null || data.userId <= 0) {
        // Keep empty values so field hints remain visible when no data exists.
        return;
      }

      targetWeightController.text =
          data.targetWeight != null ? data.targetWeight!.toString() : '';
      weeklyWorkoutGoalController.text = data.weeklyWorkoutGoal != null
          ? data.weeklyWorkoutGoal!.toString()
          : '';
      dailyStepsGoalController.text =
          data.dailyStepGoal != null ? data.dailyStepGoal!.toString() : '';
      sleepTargetHoursController.text =
          data.sleepTarget != null ? data.sleepTarget!.toString() : '';
      hydrationTargetController.text =
          data.waterTarget != null ? data.waterTarget!.toString() : '';

      goalsStartDate.value = data.startDate ?? '';
      goalsEndDate.value = data.endDate ?? '';

      // Load supplement checkboxes from API
      selectedSupplements.assignAll(data.supplementRecommendation);
    } catch (_) {
      // Intentionally silent: keep inputs empty and hints visible.
    } finally {
      isLoadingGoals.value = false;
    }
  }

  Future<void> fetchProgramSetDetails() async {
    if (isLoadingAssignedProgram.value) {
      return;
    }

    final int programSetId = currentProgramSetId.value;
    if (programSetId <= 0) {
      assignedProgram.value = null;
      assignedProgramError.value = 'Program set id not found.';
      return;
    }

    isLoadingAssignedProgram.value = true;
    assignedProgramError.value = '';

    try {
      final ProgramSetDetailsResponseModel response =
          await _programSetDetailsService.fetchProgramSetDetails(programSetId);
      assignedProgram.value = response.item;

      if (response.item == null) {
        assignedProgramError.value = response.message.isNotEmpty
            ? response.message
            : 'No program context found.';
      }
    } catch (e) {
      assignedProgram.value = null;
      assignedProgramError.value = _normalizeErrorMessage(e);
    } finally {
      isLoadingAssignedProgram.value = false;
    }
  }

  Future<void> fetchTrainerNotes() async {
    if (isLoadingTrainerNotes.value || currentClientId.value <= 0) {
      return;
    }
    isLoadingTrainerNotes.value = true;
    trainerNotesError.value = '';
    try {
      final TrainerNotesResponse response =
          await _trainerNotesService.fetchTrainerNotes(
        currentClientId.value,
      );
      trainerNotes.assignAll(response.notes);
    } catch (e) {
      trainerNotesError.value = _normalizeErrorMessage(e);
      trainerNotes.clear();
    } finally {
      isLoadingTrainerNotes.value = false;
    }
  }

  Future<bool> submitTrainerNote() async {
    if (isSavingTrainerNote.value || currentClientId.value <= 0) {
      return false;
    }
    final String note = trainerNoteController.text.trim();
    if (note.isEmpty) {
      _showInfo('Write a note before saving.');
      return false;
    }
    isSavingTrainerNote.value = true;
    trainerNotesError.value = '';
    try {
      await _trainerNotesService.submitTrainerNote(
        userId: currentClientId.value,
        note: note,
      );
      trainerNoteController.clear();
      await fetchTrainerNotes();
      _showSuccess('Note saved successfully');
      return true;
    } catch (e) {
      trainerNotesError.value = _normalizeErrorMessage(e);
      _showError(trainerNotesError.value);
      return false;
    } finally {
      isSavingTrainerNote.value = false;
    }
  }

  Future<void> deleteTrainerNote(int noteId) async {
    if (deletingNoteId.value == noteId) return;
    deletingNoteId.value = noteId;
    try {
      await _trainerNotesService.deleteTrainerNote(noteId);
      trainerNotes.removeWhere((TrainerNote n) => n.id == noteId);
      _showSuccess('Note deleted');
    } catch (e) {
      _showError(_normalizeErrorMessage(e));
    } finally {
      deletingNoteId.value = 0;
    }
  }

  void toggleSupplement(String supplement) {
    if (selectedSupplements.contains(supplement)) {
      selectedSupplements.remove(supplement);
    } else {
      selectedSupplements.add(supplement);
    }
  }

  Future<bool> submitGoals() async {
    if (isSavingGoals.value) {
      return false;
    }

    if (currentClientId.value <= 0) {
      _showError(
          'Client id not found. Please reload the client list and try again.');
      return false;
    }

    final String targetWeightText = targetWeightController.text.trim();
    final String weeklyWorkoutText = weeklyWorkoutGoalController.text.trim();
    final String dailyStepsText = dailyStepsGoalController.text.trim();
    final String sleepTargetText = sleepTargetHoursController.text.trim();
    final String hydrationTargetText = hydrationTargetController.text.trim();

    if (targetWeightText.isEmpty &&
        weeklyWorkoutText.isEmpty &&
        dailyStepsText.isEmpty &&
        sleepTargetText.isEmpty &&
        hydrationTargetText.isEmpty) {
      _showInfo('Enter at least one goal before saving.');
      return false;
    }

    final double? targetWeight = double.tryParse(targetWeightText);
    final int? weeklyWorkoutGoal = int.tryParse(weeklyWorkoutText);
    final int? dailyStepsGoal = int.tryParse(dailyStepsText);
    final double? sleepTarget =
        sleepTargetText.isEmpty ? null : double.tryParse(sleepTargetText);
    final double? waterTarget = hydrationTargetText.isEmpty
        ? null
        : double.tryParse(hydrationTargetText);

    if (targetWeightText.isNotEmpty && targetWeight == null) {
      _showError('Target weight must be a valid number.');
      return false;
    }
    if (weeklyWorkoutText.isNotEmpty && weeklyWorkoutGoal == null) {
      _showError('Weekly workout goal must be a whole number.');
      return false;
    }
    if (dailyStepsText.isNotEmpty && dailyStepsGoal == null) {
      _showError('Daily steps goal must be a whole number.');
      return false;
    }
    if (sleepTargetText.isNotEmpty && sleepTarget == null) {
      _showError('Sleep target must be a valid number.');
      return false;
    }
    if (hydrationTargetText.isNotEmpty && waterTarget == null) {
      _showError('Hydration target must be a valid number.');
      return false;
    }

    isSavingGoals.value = true;
    goalsSubmitError.value = '';

    try {
      final GoalsResponseModel response = await _goalsService.submitGoals(
        GoalsRequestModel(
          clientId: currentClientId.value,
          targetWeight: targetWeight,
          weeklyWorkoutGoal: weeklyWorkoutGoal,
          dailyStepsGoal: dailyStepsGoal,
          sleepTarget: sleepTarget,
          waterTarget: waterTarget,
          startDate: goalsStartDate.value.isNotEmpty
              ? goalsStartDate.value
              : _dateOnly(DateTime.now()),
          endDate: goalsEndDate.value.isNotEmpty
              ? goalsEndDate.value
              : _dateOnly(DateTime.now().add(const Duration(days: 90))),
          supplementRecommendation: selectedSupplements.toList(),
        ),
      );

      _showSuccess(
        response.message.isEmpty
            ? 'Goals saved successfully'
            : response.message,
      );
      return true;
    } catch (e) {
      goalsSubmitError.value = _normalizeErrorMessage(e);
      _showError(goalsSubmitError.value);
      return false;
    } finally {
      isSavingGoals.value = false;
    }
  }

  String _normalizeErrorMessage(Object error) {
    final String raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw;
  }

  int _resolveProgramSetId(ClientModel client) {
    final int? programSetId = client.programSetId;
    if (programSetId != null && programSetId > 0) {
      return programSetId;
    }

    return 1;
  }

  String _dateOnly(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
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

  Future<void> fetchAvailablePrograms() async {
    if (isLoadingPrograms.value) {
      return;
    }

    isLoadingPrograms.value = true;

    try {
      final ProgramSetsResponseModel response =
          await _programSetsService.fetchProgramSets();
      availablePrograms.assignAll(response.items);
    } catch (e) {
      debugPrint('Error fetching available programs: $e');
    } finally {
      isLoadingPrograms.value = false;
    }
  }

  Future<bool> assignProgramToClient() async {
    if (isAssigningProgram.value) {
      return false;
    }

    if (selectedProgramToAssign.value == null) {
      _showInfo('Please select a program first.');
      return false;
    }

    if (currentClientId.value <= 0) {
      _showError('Client ID not found.');
      return false;
    }

    isAssigningProgram.value = true;

    try {
      final response = await _assignProgramService.assignUsers(
        AssignProgramUsersRequestModel(
          programSetId: selectedProgramToAssign.value!.id,
          userIds: <int>[currentClientId.value],
        ),
      );

      _showSuccess(
        response.message.isEmpty
            ? 'Program assigned successfully.'
            : response.message,
      );

      currentProgramSetId.value = selectedProgramToAssign.value!.id;
      selectedProgramToAssign.value = null;

      await fetchProgramSetDetails();
      await fetchClientCard();
      return true;
    } catch (e) {
      _showError(_normalizeErrorMessage(e));
      return false;
    } finally {
      isAssigningProgram.value = false;
    }
  }

  @override
  void onClose() {
    targetWeightController.dispose();
    weeklyWorkoutGoalController.dispose();
    dailyStepsGoalController.dispose();
    sleepTargetHoursController.dispose();
    trainerNoteController.dispose();
    hydrationTargetController.dispose();
    super.onClose();
  }
}
