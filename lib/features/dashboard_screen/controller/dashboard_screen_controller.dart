import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/dashboard_models.dart';
import '../data/dashboard_service.dart';

class DashboardScreenController extends GetxController {
  DashboardScreenController({DashboardService? service})
      : _service = service ?? DashboardService();

  final DashboardService _service;

  final RxList<DashboardStatModel> _stats = <DashboardStatModel>[].obs;
  final RxList<DashboardProductModel> _recentProducts =
      <DashboardProductModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString loadError = ''.obs;
  bool _isFetching = false;

  List<DashboardStatModel> get stats => _stats;
  List<DashboardProductModel> get recentProducts => _recentProducts;

  List<DashboardStatModel> get upperStats =>
      _stats.take(2).toList(growable: false);

  DashboardStatModel? get lowerStat => _stats.length > 2 ? _stats[2] : null;

  @override
  void onInit() {
    super.onInit();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData({bool showLoader = true}) async {
    if (_isFetching) {
      return;
    }

    _isFetching = true;
    if (showLoader || _stats.isEmpty) {
      isLoading.value = true;
    }
    loadError.value = '';

    try {
      final DashboardDataWrapper data = await _service.getDashboardData();
      _stats.assignAll(_buildStats(data));
      _recentProducts.assignAll(data.recentProducts);
    } catch (error) {
      loadError.value = _normalizeErrorMessage(error);
      if (_stats.isEmpty) {
        _recentProducts.clear();
      }
    } finally {
      _isFetching = false;
      isLoading.value = false;
    }
  }

  List<DashboardStatModel> _buildStats(DashboardDataWrapper data) {
    return <DashboardStatModel>[
      const DashboardStatModel(
        title: 'Total Products',
        value: 0,
        icon: Icons.inventory_2_outlined,
        iconColor: Color(0xFF25A7A1),
        iconBackgroundColor: Color(0xFFD3EFEC),
      ),
      const DashboardStatModel(
        title: 'Active Products',
        value: 0,
        icon: Icons.check_circle_outline,
        iconColor: Color(0xFF10A777),
        iconBackgroundColor: Color(0xFFD3EFE5),
      ),
      const DashboardStatModel(
        title: 'Draft Products',
        value: 0,
        icon: Icons.description_outlined,
        iconColor: Color(0xFFF2A007),
        iconBackgroundColor: Color(0xFFFBEFD9),
      ),
    ].asMap().entries.map((entry) {
      switch (entry.key) {
        case 0:
          return DashboardStatModel(
            title: entry.value.title,
            value: data.totalProducts,
            icon: entry.value.icon,
            iconColor: entry.value.iconColor,
            iconBackgroundColor: entry.value.iconBackgroundColor,
          );
        case 1:
          return DashboardStatModel(
            title: entry.value.title,
            value: data.activeProducts,
            icon: entry.value.icon,
            iconColor: entry.value.iconColor,
            iconBackgroundColor: entry.value.iconBackgroundColor,
          );
        default:
          return DashboardStatModel(
            title: entry.value.title,
            value: data.draftProducts,
            icon: entry.value.icon,
            iconColor: entry.value.iconColor,
            iconBackgroundColor: entry.value.iconBackgroundColor,
          );
      }
    }).toList(growable: false);
  }

  String _normalizeErrorMessage(Object error) {
    final String raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '').trim();
    }
    return raw.trim();
  }
}
