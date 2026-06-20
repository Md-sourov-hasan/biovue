import 'dart:async';

import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LandingPageController extends GetxController {
  LandingPageController({NetworkCaller? networkCaller})
      : _networkCaller = networkCaller ?? NetworkCaller();

  final NetworkCaller _networkCaller;
  final PageController featurePager = PageController(viewportFraction: 0.9);
  PageController? partnersPageController;
  final RxInt featureIndex = 0.obs;
  final RxInt partnerIndex = 0.obs;
  final RxList<LandingPartner> partners = <LandingPartner>[].obs;
  final RxBool isLoadingPartners = false.obs;
  final RxString partnersError = ''.obs;
  static const List<LandingPartner> _dummyPartners = <LandingPartner>[
    LandingPartner(
      id: -1,
      name: 'Nike',
      company: 'Nike',
      imageUrl: '',
    ),
    LandingPartner(
      id: -2,
      name: 'Puma',
      company: 'Puma',
      imageUrl: '',
    ),
    LandingPartner(
      id: -3,
      name: 'Reebok',
      company: 'Reebok',
      imageUrl: '',
    ),
  ];
  Timer? _featureAutoScrollTimer;
  Timer? _partnerAutoScrollTimer;
  int _featureCount = 0;
  int _partnerCount = 0;
  double _partnerItemExtent = 0;

  @override
  void onInit() {
    super.onInit();
    fetchPartners();
  }

  Future<void> fetchPartners() async {
    _partnerAutoScrollTimer?.cancel();
    _partnerAutoScrollTimer = null;
    isLoadingPartners.value = true;
    partnersError.value = '';
    partnerIndex.value = 0;
    if (partnersPageController != null && partnersPageController!.hasClients) {
      partnersPageController!.jumpToPage(0);
    }

    try {
      final response = await _networkCaller.getRequest(ApiEndpoints.partners);
      debugPrint('Partners API response: ${response.responseData}');

      if (!response.isSuccess ||
          response.responseData is! Map<String, dynamic>) {
        partners.clear();
        partnersError.value = response.errorMessage.isNotEmpty
            ? response.errorMessage
            : 'Could not load partners.';
        debugPrint(
          'Partners API failed: status=${response.statusCode}, '
          'message=${partnersError.value}',
        );
        return;
      }

      final Map<String, dynamic> payload =
          response.responseData as Map<String, dynamic>;
      final List<dynamic> rawPartners =
          payload['data'] as List<dynamic>? ?? <dynamic>[];

      final List<LandingPartner> apiPartners = rawPartners
          .whereType<Map<String, dynamic>>()
          .map(LandingPartner.fromJson)
          .toList(growable: false);
      partners.assignAll(<LandingPartner>[
        ...apiPartners,
        ..._dummyPartners,
      ]);
      debugPrint('Partners loaded successfully: ${partners.length}');
    } catch (error, stackTrace) {
      partners.clear();
      partnersError.value = 'Could not load partners.';
      debugPrint('Partners API exception: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      isLoadingPartners.value = false;
    }
  }

  @override
  void onClose() {
    _featureAutoScrollTimer?.cancel();
    _partnerAutoScrollTimer?.cancel();
    featurePager.dispose();
    partnersPageController?.dispose();
    super.onClose();
  }

  void configurePartnersPageController(double viewportFraction) {
    if (partnersPageController != null) {
      if ((partnersPageController!.viewportFraction - viewportFraction).abs() <
          0.01) {
        return;
      }
      partnersPageController!.dispose();
    }
    partnersPageController = PageController(
      viewportFraction: viewportFraction,
      initialPage: partnerIndex.value,
    );
  }

  void onPartnerPageChanged({
    required int value,
  }) {
    partnerIndex.value = value;
    _startPartnerAutoScroll();
  }

  void configurePartnerAutoScroll({
    required int totalPartners,
  }) {
    if (_partnerCount == totalPartners && _partnerAutoScrollTimer != null) {
      return;
    }

    _partnerCount = totalPartners;
    _startPartnerAutoScroll();
  }

  void _startPartnerAutoScroll() {
    _partnerAutoScrollTimer?.cancel();

    if (_partnerCount < 2) {
      return;
    }

    _partnerAutoScrollTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => _advancePartnerPage(),
    );
  }

  void _advancePartnerPage() {
    if (partnersPageController == null ||
        !partnersPageController!.hasClients ||
        _partnerCount < 2) {
      return;
    }

    final int nextPage = (partnerIndex.value + 1) % _partnerCount;
    partnersPageController!.animateToPage(
      nextPage,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOut,
    );
  }

  void onFeaturePageChanged({
    required int value,
  }) {
    featureIndex.value = value;
    _startFeatureAutoScroll();
  }

  void configureFeatureAutoScroll({
    required int totalFeatures,
  }) {
    if (_featureCount == totalFeatures && _featureAutoScrollTimer != null) {
      return;
    }

    _featureCount = totalFeatures;
    _startFeatureAutoScroll();
  }

  void _startFeatureAutoScroll() {
    _featureAutoScrollTimer?.cancel();

    if (_featureCount < 2) {
      return;
    }

    _featureAutoScrollTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) => _advanceFeaturePage(),
    );
  }

  void _advanceFeaturePage() {
    if (!featurePager.hasClients || _featureCount < 2) {
      return;
    }

    final int nextPage = (featureIndex.value + 1) % _featureCount;
    featurePager.animateToPage(
      nextPage,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  Future<void> onGetStartedPressed() async {
    final String professionType = await StorageService.professionType ?? "";
    final String token = await StorageService.token ?? "";

    final String navigationRoute;

    if (StorageService.shouldRouteToCameraAccess()) {
      navigationRoute = AppRoute.getCameraAccess();
    } else if (professionType.toLowerCase() == 'trainer_coach') {
      navigationRoute = AppRoute.getTrainerDashboard();
    } else if (professionType.toLowerCase() == 'nutritionist') {
      navigationRoute = AppRoute.getNutritionistDashboard();
    } else if (professionType.toLowerCase() == 'supplement_supplier') {
      navigationRoute = AppRoute.getDashboardScreenModuleRoute();
    } else {
      navigationRoute = AppRoute.getUserMenubar();
    }

    if (token.isNotEmpty) {
      Get.offAllNamed(navigationRoute);
    } else {
      Get.offAllNamed(AppRoute.getRoleselection());
    }
  }
}

class LandingPartner {
  const LandingPartner({
    required this.id,
    required this.name,
    required this.company,
    required this.imageUrl,
  });

  factory LandingPartner.fromJson(Map<String, dynamic> json) {
    return LandingPartner(
      id: int.tryParse('${json['id'] ?? ''}') ?? 0,
      name: '${json['name'] ?? json['company'] ?? 'Partner'}'.trim(),
      company: '${json['company'] ?? json['name'] ?? 'Partner'}'.trim(),
      imageUrl: '${json['image_url'] ?? ''}'.trim(),
    );
  }

  final int id;
  final String name;
  final String company;
  final String imageUrl;
}
