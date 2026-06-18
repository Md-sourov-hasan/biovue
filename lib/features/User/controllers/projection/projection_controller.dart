import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:biovue/core/core.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/User/presentation/projection/models/projection_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class ProjectionController extends GetxController {
  ProjectionController();

  static const String lockedResolution = "4K";
  static const String _defaultResolution = "2K";
  static const Duration _projectionAnimationWindow = Duration(seconds: 84);
  static const Duration _projectionAnimationTick = Duration(milliseconds: 180);

  final NetworkCaller _networkCaller = NetworkCaller();
  final RxInt selectedHorizonIndex = 2.obs;

  final RxDouble progress = 0.0.obs;
  final RxBool isProjecting = false.obs;
  final RxInt elapsedProjectionSeconds = 0.obs;
  final RxString projectionStatusTitle = 'Preparing your projection'.obs;
  final RxString projectionStatusMessage =
      'Uploading your baseline photo and lifestyle data.'.obs;

  final durationList = [
    "6 months",
    "1 year",
    "5 years",
  ];

  final selectDuration = "".obs;

  final resulationList = ["1K", "2K", "4K"];
  final selectResulation = "".obs;

  final Rxn<ProjectionApiResponse> currentLifestyleProjection =
      Rxn<ProjectionApiResponse>();
  final Rxn<ProjectionApiResponse> improvedLifestyleProjection =
      Rxn<ProjectionApiResponse>();
  final RxBool currentLifestyleCompleted = false.obs;
  final RxBool improvedLifestyleCompleted = false.obs;
  final RxBool currentLifestyleSucceeded = false.obs;
  final RxBool improvedLifestyleSucceeded = false.obs;
  final RxList<CombinedProjectionApiResponse> projectionHistory =
      <CombinedProjectionApiResponse>[].obs;
  final RxInt projectionHistoryTotalCount = 0.obs;
  final RxBool isProjectionHistoryLoading = true.obs;
  final RxBool hasLoadedProjectionHistory = false.obs;
  final RxString projectionHistoryError = ''.obs;

  final RxnString selectedBaselineImagePath = RxnString();

  final ImagePicker _picker = ImagePicker();

  Timer? _projectionTimer;
  DateTime? _projectionStartedAt;

  bool get hasSelectedBaselineImage {
    final path = (selectedBaselineImagePath.value ?? '').trim();
    return path.isNotEmpty;
  }

  String? get baselineImagePath {
    final path = (selectedBaselineImagePath.value ?? '').trim();
    return path.isEmpty ? null : path;
  }

  bool get hasProjectionResults =>
      currentLifestyleProjection.value != null ||
      improvedLifestyleProjection.value != null;

  bool get hasPartialProjectionFailure =>
      (currentLifestyleCompleted.value && !currentLifestyleSucceeded.value) ||
      (improvedLifestyleCompleted.value && !improvedLifestyleSucceeded.value);

  @override
  void onInit() {
    super.onInit();
    selectDurationOption(durationList[selectedHorizonIndex.value]);
    selectResolutionOption(_defaultResolution);
    unawaited(_recoverLostBaselineImage());
    unawaited(_loadInitialProjectionHistory());
  }

  Future<void> _recoverLostBaselineImage() async {
    try {
      final LostDataResponse response = await _picker.retrieveLostData();
      AppLoggerHelper.debug(
        'PROJECTION_PICKER_LOST_DATA: isEmpty=${response.isEmpty}',
      );
      if (response.isEmpty) {
        return;
      }

      final List<XFile> files = response.files ?? <XFile>[];
      final XFile? restoredFile =
          files.isNotEmpty ? files.first : response.file;
      if (restoredFile != null) {
        selectedBaselineImagePath.value = restoredFile.path;
        AppLoggerHelper.debug(
          'PROJECTION_PICKER_LOST_DATA_RESTORED: ${restoredFile.path}',
        );
      }

      if (response.exception != null) {
        AppLoggerHelper.error(
          'PROJECTION_PICKER_LOST_DATA_EXCEPTION',
          response.exception,
        );
      }
    } catch (error) {
      AppLoggerHelper.error(
        'PROJECTION_PICKER_LOST_DATA_RECOVERY_FAILED',
        error,
      );
    }
  }

  Future<void> _loadInitialProjectionHistory() async {
    final UserPlanAccessController planAccess =
        UserPlanAccessController.ensureRegistered();
    await planAccess.refreshIfNeeded();
    if (planAccess.isFeatureLocked(UserPlanFeature.projection)) {
      isProjectionHistoryLoading.value = false;
      hasLoadedProjectionHistory.value = true;
      projectionHistoryError.value = '';
      return;
    }
    await fetchProjectionHistory();
  }

  void selectHorizon(int index) {
    if (index < 0 || index >= durationList.length) {
      return;
    }
    selectDurationOption(durationList[index]);
  }

  void selectDurationOption(String duration) {
    selectDuration.value = duration;
    final int index = durationList.indexOf(duration);
    if (index >= 0) {
      selectedHorizonIndex.value = index;
    }
  }

  bool isResolutionLocked(String resolution) {
    final String normalized = resolution.trim().toUpperCase();
    if (normalized != lockedResolution) {
      return false;
    }

    final UserPlanAccessController planAccess =
        UserPlanAccessController.ensureRegistered();
    final bool hasActivePlan =
        planAccess.activePlan.value != null || planAccess.hasPlan;

    return !hasActivePlan || planAccess.isPlanExpired.value;
  }

  void selectResolutionOption(String resolution) {
    if (isResolutionLocked(resolution)) {
      return;
    }
    selectResulation.value = resolution;
  }

  Future<void> pickImages() async {
    AppLoggerHelper.debug('PROJECTION_PICKER_OPEN_SOURCE_SHEET');
    final ImageSource? source = await Get.bottomSheet<ImageSource>(
      backgroundColor: AppColors.badgeBg,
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

    AppLoggerHelper.debug('PROJECTION_PICKER_SOURCE_RESULT: $source');
    if (source == null) return;

    try {
      AppLoggerHelper.debug('PROJECTION_PICKER_LAUNCH: source=$source');
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1280,
      );

      if (image == null) {
        AppLoggerHelper.debug('PROJECTION_PICKER_RESULT: cancelled');
        return;
      }

      selectedBaselineImagePath.value = image.path;
      AppLoggerHelper.debug('PROJECTION_PICKER_RESULT: path=${image.path}');
    } catch (error) {
      AppLoggerHelper.error('PROJECTION_PICKER_FAILED', error);
      EasyLoading.showError(
        'Could not open or read the selected image. Please try again.',
      );
    }
  }

  void removeImage() {
    selectedBaselineImagePath.value = null;
  }

  Future<void> fetchProjectionHistory({bool showLoader = true}) async {
    final String? authToken = _authorizationToken;
    if (authToken == null) {
      isProjectionHistoryLoading.value = false;
      hasLoadedProjectionHistory.value = true;
      projectionHistoryError.value = '';
      return;
    }

    if (showLoader || !hasLoadedProjectionHistory.value) {
      isProjectionHistoryLoading.value = true;
    }
    projectionHistoryError.value = '';

    try {
      // Previous API (kept as requested):
      // final response = await _networkCaller.getRequest(
      //   ApiEndpoints.getProjectionGallery(userId),
      //   timeoutSeconds: 60,
      // );
      final response = await _networkCaller.getRequest(
        ApiEndpoints.myProjectionGallery,
        token: authToken,
        timeoutSeconds: 60,
      );

      AppLoggerHelper.debug(
        "Projection gallery response: ${response.responseData}",
      );
      _debugPrintProjectionPayload(
        'PROJECTION_HISTORY_RESPONSE_BODY',
        response.responseData,
      );

      if (!response.isSuccess) {
        projectionHistoryError.value = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Unable to load projection history';
        return;
      }

      final ProjectionGalleryResponse? gallery =
          ProjectionGalleryResponse.fromMap(
        _asStringKeyedMap(response.responseData),
      );

      AppLoggerHelper.debug(
        'PROJECTION_HISTORY_PARSE_RESULT: '
        'galleryFound=${gallery != null}, '
        'count=${gallery?.projections.length ?? 0}, '
        'total=${gallery?.totalCount ?? 0}',
      );

      if (gallery == null) {
        projectionHistoryError.value = 'Projection history returned empty data';
        return;
      }

      final List<CombinedProjectionApiResponse> items =
          List<CombinedProjectionApiResponse>.from(gallery.projections)
            ..sort(
              (CombinedProjectionApiResponse a,
                  CombinedProjectionApiResponse b) {
                final DateTime first =
                    DateTime.tryParse(a.createdAt) ?? DateTime(1970);
                final DateTime second =
                    DateTime.tryParse(b.createdAt) ?? DateTime(1970);
                return second.compareTo(first);
              },
            );

      projectionHistory.assignAll(items);
      projectionHistoryTotalCount.value = gallery.totalCount;
    } catch (e) {
      projectionHistoryError.value = e.toString();
    } finally {
      isProjectionHistoryLoading.value = false;
      hasLoadedProjectionHistory.value = true;
    }
  }

  /// MAIN API CALL
  Future<void> generateProjection() async {
    if (isProjecting.value) {
      return;
    }

    final UserPlanAccessController planAccess =
        UserPlanAccessController.ensureRegistered();
    final bool canUseProjection = await planAccess.ensureAccess(
      UserPlanFeature.projection,
    );
    if (!canUseProjection) {
      return;
    }

    final String? userId = StorageService.userId;
    AppLoggerHelper.debug("userID: $userId");
    try {
      if (!hasSelectedBaselineImage) {
        EasyLoading.showInfo('Please add a baseline photo first.');
        return;
      }
      if (userId == null || userId.trim().isEmpty) {
        EasyLoading.showError('Please sign in again to continue.');
        return;
      }

      if (selectDuration.value.trim().isEmpty) {
        selectDurationOption(durationList[selectedHorizonIndex.value]);
      }

      if (selectResulation.value.trim().isEmpty ||
          isResolutionLocked(selectResulation.value)) {
        selectResolutionOption(_defaultResolution);
      }

      isProjecting.value = true;
      _resetProjectionState();
      startProjectionProgress();

      final _CombinedProjectionRequestResult result =
          await _runCombinedProjectionRequest(userId: userId.trim());

      currentLifestyleCompleted.value = true;
      improvedLifestyleCompleted.value = true;
      currentLifestyleSucceeded.value = result.currentProjection != null;
      improvedLifestyleSucceeded.value = result.improvedProjection != null;
      currentLifestyleProjection.value = result.currentProjection;
      improvedLifestyleProjection.value = result.improvedProjection;
      _syncProjectionStatus();

      final bool hasAnyProjection = currentLifestyleProjection.value != null ||
          improvedLifestyleProjection.value != null;

      if (hasAnyProjection) {
        projectionStatusTitle.value = 'Projection ready';
        projectionStatusMessage.value =
            'Your comparison view is ready to explore.';
        progress.value = 1.0;
        await Future<void>.delayed(const Duration(milliseconds: 300));
        planAccess.registerProjectionGeneration();
        fetchProjectionHistory(showLoader: false);
        unawaited(planAccess.refresh(force: true));
      } else {
        EasyLoading.showError(
          'We could not generate your projection right now. Please try again.',
        );
      }

      if (hasProjectionResults && hasPartialProjectionFailure) {
        EasyLoading.showInfo(
          'One projection is ready. The other scenario could not be completed this time.',
        );
      } else {
        AppLoggerHelper.debug(
          "Projection responses: "
          "current=${currentLifestyleProjection.value?.projectionId}, "
          "guided=${improvedLifestyleProjection.value?.projectionId}",
        );
      }
    } catch (e) {
      EasyLoading.showError(
        'Something went wrong while preparing your projection. Please try again.',
      );
    } finally {
      _projectionTimer?.cancel();
      _projectionStartedAt = null;
      isProjecting.value = false;
    }
  }

  /// Optional Fake progress animation while API runs
  void startProjectionProgress() {
    _projectionTimer?.cancel();
    _projectionStartedAt = DateTime.now();
    progress.value = 0.0;
    elapsedProjectionSeconds.value = 0;
    _syncProjectionStatus();

    _projectionTimer = Timer.periodic(_projectionAnimationTick, (timer) {
      final DateTime startedAt = _projectionStartedAt ?? DateTime.now();
      final Duration elapsed = DateTime.now().difference(startedAt);
      elapsedProjectionSeconds.value = elapsed.inSeconds;
      progress.value = _calculateProjectedProgress(elapsed);
      _syncProjectionStatus(elapsed: elapsed);

      if (progress.value >= 0.96) {
        progress.value = 0.96;
      }
    });
  }

  void _resetProjectionState() {
    progress.value = 0.0;
    elapsedProjectionSeconds.value = 0;
    projectionStatusTitle.value = 'Preparing your projection';
    projectionStatusMessage.value =
        'Uploading your baseline photo and lifestyle data.';
    currentLifestyleProjection.value = null;
    improvedLifestyleProjection.value = null;
    currentLifestyleCompleted.value = false;
    improvedLifestyleCompleted.value = false;
    currentLifestyleSucceeded.value = false;
    improvedLifestyleSucceeded.value = false;
  }

  double _calculateProjectedProgress(Duration elapsed) {
    final int cappedMillis = math.min(
      elapsed.inMilliseconds,
      _projectionAnimationWindow.inMilliseconds,
    );
    final double ratio =
        cappedMillis / _projectionAnimationWindow.inMilliseconds;
    final double eased = 1 - math.pow(1 - ratio, 3).toDouble();
    return (0.04 + (eased * 0.90)).clamp(0.04, 0.94).toDouble();
  }

  void _syncProjectionStatus({Duration? elapsed}) {
    if (currentLifestyleCompleted.value && improvedLifestyleCompleted.value) {
      projectionStatusTitle.value = 'Finalizing your comparison';
      projectionStatusMessage.value =
          'Both future scenarios are ready. Preparing the side-by-side results.';
      return;
    }

    final int elapsedSeconds =
        elapsed?.inSeconds ?? elapsedProjectionSeconds.value;

    if (elapsedSeconds < 10) {
      projectionStatusTitle.value = 'Preparing your baseline';
      projectionStatusMessage.value =
          'Uploading your photo and aligning it with your profile data.';
      return;
    }

    if (elapsedSeconds < 30) {
      projectionStatusTitle.value = 'Running both projections';
      projectionStatusMessage.value =
          'Current lifestyle and BioVue-guided scenarios are being generated together.';
      return;
    }

    if (elapsedSeconds < 55) {
      projectionStatusTitle.value = 'Modeling biometric changes';
      projectionStatusMessage.value =
          'Analyzing projected body composition, BMI, and lifestyle-driven markers.';
      return;
    }

    projectionStatusTitle.value = 'Polishing your results';
    projectionStatusMessage.value =
        'Finishing projection images and preparing a smooth comparison view.';
  }

  Future<_CombinedProjectionRequestResult> _runCombinedProjectionRequest({
    required String userId,
  }) async {
    final response = await _networkCaller.multipartRequest(
      ApiEndpoints.createProjection,
      method: "POST",
      timeoutSeconds: 120,
      token: _authorizationToken,
      fields: {
        "user_id": userId,
        "timeframe": selectDuration.value,
        "resolution": selectResulation.value,
      },
      files: [
        await http.MultipartFile.fromPath(
          "image",
          baselineImagePath!,
        ),
      ],
    );

    AppLoggerHelper.debug(
      "Combined projection response: ${response.responseData}",
    );
    AppLoggerHelper.debug(
      'CREATE_PROJECTION_REQUEST_FIELDS: '
      'user_id=$userId, timeframe=${selectDuration.value}, '
      'resolution=${selectResulation.value}, image=$baselineImagePath',
    );
    _debugPrintProjectionPayload(
      'CREATE_PROJECTION_RESPONSE_BODY',
      response.responseData,
    );

    if (!response.isSuccess) {
      return _CombinedProjectionRequestResult(
        errorMessage: response.errorMessage.isNotEmpty
            ? response.errorMessage
            : "Projection generation failed",
      );
    }

    final Map<String, dynamic>? root = _asStringKeyedMap(response.responseData);
    final dynamic payload = root?['data'] ?? root;
    final Map<String, dynamic>? payloadMap = _asStringKeyedMap(payload);
    final CombinedProjectionApiResponse? projection =
        CombinedProjectionApiResponse.fromMap(
      payloadMap,
    );
    _debugLogCombinedProjectionParsing(
      source: 'CREATE_PROJECTION',
      root: root,
      payload: payloadMap,
      parsed: projection,
    );
    if (projection == null) {
      return const _CombinedProjectionRequestResult(
        errorMessage: "Projection response returned empty data",
      );
    }

    return _CombinedProjectionRequestResult(
      currentProjection: projection.currentLifestyleProjection,
      improvedProjection: projection.futureGoalProjection,
      errorMessage: projection.currentLifestyleProjection == null &&
              projection.futureGoalProjection == null
          ? "Projection response did not include any scenario data"
          : '',
    );
  }

  void _debugPrintProjectionPayload(String label, dynamic body) {
    final String rawBody = _stringifyResponseBody(body);
    const int chunkSize = 700;

    debugPrint('${label}_START');
    for (int start = 0; start < rawBody.length; start += chunkSize) {
      final int end = math.min(start + chunkSize, rawBody.length);
      debugPrint(rawBody.substring(start, end));
    }
    debugPrint('${label}_END');
  }

  void _debugLogCombinedProjectionParsing({
    required String source,
    required Map<String, dynamic>? root,
    required Map<String, dynamic>? payload,
    required CombinedProjectionApiResponse? parsed,
  }) {
    AppLoggerHelper.debug(
      '$source ROOT_KEYS: ${root?.keys.toList() ?? const <String>[]}',
    );
    AppLoggerHelper.debug(
      '$source PAYLOAD_KEYS: ${payload?.keys.toList() ?? const <String>[]}',
    );

    final Map<String, dynamic>? projections = _asStringKeyedMap(
      payload?['projections'] ??
          payload?['projections_data'] ??
          payload?['scenarios'] ??
          payload?['results'],
    );
    AppLoggerHelper.debug(
      '$source SCENARIO_KEYS: ${projections?.keys.toList() ?? const <String>[]}',
    );

    final dynamic currentRaw = projections?['current_lifestyle'] ??
        projections?['currentLifestyle'] ??
        projections?['current_lifestyle_projection'] ??
        projections?['current_projection'] ??
        projections?['current'] ??
        payload?['current_lifestyle'] ??
        payload?['currentLifestyle'] ??
        payload?['current_lifestyle_projection'] ??
        payload?['current_projection'] ??
        payload?['current'];

    final dynamic futureRaw = projections?['future_goal'] ??
        projections?['futureGoal'] ??
        projections?['future_goal_projection'] ??
        projections?['future_projection'] ??
        projections?['guided'] ??
        projections?['biovue_guided'] ??
        projections?['improved_lifestyle'] ??
        payload?['future_goal'] ??
        payload?['futureGoal'] ??
        payload?['future_goal_projection'] ??
        payload?['future_projection'] ??
        payload?['guided'] ??
        payload?['biovue_guided'] ??
        payload?['improved_lifestyle'];

    AppLoggerHelper.debug(
      '$source CURRENT_RAW_KEYS: '
      '${_asStringKeyedMap(currentRaw)?.keys.toList() ?? const <String>[]}',
    );
    AppLoggerHelper.debug(
      '$source FUTURE_RAW_KEYS: '
      '${_asStringKeyedMap(futureRaw)?.keys.toList() ?? const <String>[]}',
    );
    AppLoggerHelper.debug(
      '$source PARSED_RESULT: '
      'combined=${parsed != null}, '
      'current=${parsed?.currentLifestyleProjection != null}, '
      'future=${parsed?.futureGoalProjection != null}, '
      'id=${parsed?.projectionId ?? ''}',
    );
  }

  String _stringifyResponseBody(dynamic body) {
    if (body == null) {
      return '<null>';
    }
    if (body is String) {
      return body;
    }
    try {
      return const JsonEncoder.withIndent('  ').convert(body);
    } catch (_) {
      return body.toString();
    }
  }

  Map<String, dynamic>? _asStringKeyedMap(dynamic value) {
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

  String? get _authorizationToken {
    final String token = (StorageService.token ?? '').trim();
    if (token.isEmpty) {
      return null;
    }

    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    if (tokenType.isEmpty) {
      return 'Bearer $token';
    }

    return '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';
  }

  @override
  void onClose() {
    _projectionTimer?.cancel();
    super.onClose();
  }
}

class _CombinedProjectionRequestResult {
  const _CombinedProjectionRequestResult({
    this.currentProjection,
    this.improvedProjection,
    this.errorMessage = '',
  });

  final ProjectionApiResponse? currentProjection;
  final ProjectionApiResponse? improvedProjection;
  final String errorMessage;
}
