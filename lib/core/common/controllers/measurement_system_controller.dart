import 'package:biovue/core/services/storage_service.dart';
import 'package:get/get.dart';

class MeasurementSystemController extends GetxController {
  MeasurementSystemController._();

  static const String metric = 'Metric';
  static const String imperial = 'Imperial';
  static const double _cmPerInch = 2.54;
  static const double _lbsPerKg = 2.2046226218;

  static MeasurementSystemController ensureRegistered() {
    if (Get.isRegistered<MeasurementSystemController>()) {
      return Get.find<MeasurementSystemController>();
    }

    return Get.put(MeasurementSystemController._(), permanent: true);
  }

  final RxString selectedSystem =
      _normalizeSystem(StorageService.measurementSystem).obs;

  List<String> get options => const <String>[metric, imperial];

  bool get isMetric => _isMetricSystem(selectedSystem.value);
  bool get isImperial => !isMetric;
  String get currentSystem => selectedSystem.value;
  String get heightUnitLabel => isMetric ? 'cm' : 'inch';
  String get weightUnitLabel => isMetric ? 'kg' : 'lbs';
  String get heightFieldLabel => 'Height ($heightUnitLabel)';
  String get weightFieldLabel => 'Weight ($weightUnitLabel)';

  Future<void> setSystem(String? system) async {
    final String normalized = _normalizeSystem(system);
    if (selectedSystem.value == normalized) {
      return;
    }

    selectedSystem.value = normalized;
    await StorageService.saveMeasurementSystem(normalized);
  }

  String heightFieldLabelFor(String? system) {
    return 'Height (${heightUnitLabelFor(system)})';
  }

  String weightFieldLabelFor(String? system) {
    return 'Weight (${weightUnitLabelFor(system)})';
  }

  String heightUnitLabelFor(String? system) {
    return _isMetricSystem(system) ? 'cm' : 'inch';
  }

  String weightUnitLabelFor(String? system) {
    return _isMetricSystem(system) ? 'kg' : 'lbs';
  }

  String convertDisplayedHeight(
    String rawValue, {
    required String fromSystem,
    required String toSystem,
  }) {
    final double? parsed = _tryParse(rawValue);
    if (parsed == null) {
      return rawValue;
    }

    final double cm =
        _isMetricSystem(fromSystem) ? parsed : parsed * _cmPerInch;
    final double nextValue = _isMetricSystem(toSystem) ? cm : (cm / _cmPerInch);
    return _formatNumber(nextValue);
  }

  String convertDisplayedWeight(
    String rawValue, {
    required String fromSystem,
    required String toSystem,
  }) {
    final double? parsed = _tryParse(rawValue);
    if (parsed == null) {
      return rawValue;
    }

    final double kg =
        _isMetricSystem(fromSystem) ? parsed : (parsed / _lbsPerKg);
    final double nextValue = _isMetricSystem(toSystem) ? kg : (kg * _lbsPerKg);
    return _formatNumber(nextValue);
  }

  String displayHeightFromMetric(String rawMetricValue, {String? system}) {
    final double? parsed = _tryParse(rawMetricValue);
    if (parsed == null) {
      return rawMetricValue;
    }

    final bool useMetric = _isMetricSystem(system ?? currentSystem);
    return _formatNumber(useMetric ? parsed : (parsed / _cmPerInch));
  }

  String displayWeightFromMetric(String rawMetricValue, {String? system}) {
    final double? parsed = _tryParse(rawMetricValue);
    if (parsed == null) {
      return rawMetricValue;
    }

    final bool useMetric = _isMetricSystem(system ?? currentSystem);
    return _formatNumber(useMetric ? parsed : (parsed * _lbsPerKg));
  }

  double? heightToMetricValue(String rawDisplayedValue, {String? system}) {
    final double? parsed = _tryParse(rawDisplayedValue);
    if (parsed == null) {
      return null;
    }

    return _isMetricSystem(system ?? currentSystem)
        ? parsed
        : parsed * _cmPerInch;
  }

  double? weightToMetricValue(String rawDisplayedValue, {String? system}) {
    final double? parsed = _tryParse(rawDisplayedValue);
    if (parsed == null) {
      return null;
    }

    return _isMetricSystem(system ?? currentSystem)
        ? parsed
        : parsed / _lbsPerKg;
  }

  String formatMetricWeightValue(
    double metricWeight, {
    bool includeUnit = true,
    String? system,
  }) {
    final bool useMetric = _isMetricSystem(system ?? currentSystem);
    final double displayValue =
        useMetric ? metricWeight : (metricWeight * _lbsPerKg);
    final String text = _formatNumber(displayValue);
    if (!includeUnit) {
      return text;
    }

    return '$text ${useMetric ? 'kg' : 'lbs'}';
  }

  String formatMetricHeightValue(
    double metricHeight, {
    bool includeUnit = true,
    String? system,
  }) {
    final bool useMetric = _isMetricSystem(system ?? currentSystem);
    final double displayValue =
        useMetric ? metricHeight : (metricHeight / _cmPerInch);
    final String text = _formatNumber(displayValue);
    if (!includeUnit) {
      return text;
    }

    return '$text ${useMetric ? 'cm' : 'inch'}';
  }

  String formatMetricWeightDelta(double metricDelta, {String? system}) {
    final bool useMetric = _isMetricSystem(system ?? currentSystem);
    final double displayValue =
        useMetric ? metricDelta : (metricDelta * _lbsPerKg);
    final String sign = displayValue > 0 ? '+' : '';
    return '$sign${_formatNumber(displayValue)} ${useMetric ? 'kg' : 'lbs'}';
  }

  static bool _isMetricSystem(String? system) {
    return _normalizeSystem(system) == metric;
  }

  static String _normalizeSystem(String? system) {
    final String normalized = (system ?? '').trim().toLowerCase();
    if (normalized == imperial.toLowerCase()) {
      return imperial;
    }
    return metric;
  }

  static double? _tryParse(String? rawValue) {
    final String normalized = (rawValue ?? '').trim().replaceAll(',', '');
    if (normalized.isEmpty) {
      return null;
    }

    return double.tryParse(normalized);
  }

  static String _formatNumber(double value) {
    final String fixed = value.toStringAsFixed(1);
    if (fixed.endsWith('.0')) {
      return fixed.substring(0, fixed.length - 2);
    }

    return fixed;
  }
}
