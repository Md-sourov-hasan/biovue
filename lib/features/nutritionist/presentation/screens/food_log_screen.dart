import 'dart:convert';

import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/models/response_data.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:intl/intl.dart';

Map<String, dynamic> _asStringMap(dynamic raw) {
  if (raw is Map<String, dynamic>) {
    return raw;
  }
  if (raw is Map) {
    return raw.map(
      (dynamic key, dynamic value) => MapEntry(key.toString(), value),
    );
  }
  return <String, dynamic>{};
}

List<_FoodDraft> _parseFoods(dynamic rawFoods) {
  if (rawFoods is! List) {
    return const <_FoodDraft>[];
  }

  return rawFoods.whereType<Map>().map((Map item) {
    final String rawId =
        '${item['id'] ?? item['log_id'] ?? item['nutrition_log_id'] ?? ''}'
            .trim();
    return _FoodDraft(
      logId: rawId.isEmpty ? null : rawId,
      food: '${item['food'] ?? ''}',
      quantity: num.tryParse('${item['quantity'] ?? 0}') ?? 0,
      unit: '${item['unit'] ?? ''}',
    );
  }).toList();
}

class _FoodDraft {
  final String? logId;
  final String food;
  final num quantity;
  final String unit;

  const _FoodDraft({
    this.logId,
    required this.food,
    required this.quantity,
    required this.unit,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'food': food,
        'quantity': quantity,
        'unit': unit,
      };
}

class _NutritionMacro {
  final double value;
  final String unit;

  const _NutritionMacro({
    required this.value,
    required this.unit,
  });

  factory _NutritionMacro.fromMap(dynamic raw) {
    if (raw is Map) {
      return _NutritionMacro(
        value: double.tryParse('${raw['value'] ?? 0}') ?? 0,
        unit: '${raw['unit'] ?? ''}',
      );
    }
    return const _NutritionMacro(value: 0, unit: '');
  }
}

class _NutritionSummary {
  final _NutritionMacro calories;
  final _NutritionMacro protein;
  final _NutritionMacro carbs;
  final _NutritionMacro fat;
  final double total;
  final List<_FoodDraft> foods;

  const _NutritionSummary({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.total,
    required this.foods,
  });

  factory _NutritionSummary.empty() {
    return const _NutritionSummary(
      calories: _NutritionMacro(value: 0, unit: 'kcal'),
      protein: _NutritionMacro(value: 0, unit: 'g'),
      carbs: _NutritionMacro(value: 0, unit: 'g'),
      fat: _NutritionMacro(value: 0, unit: 'g'),
      total: 0,
      foods: <_FoodDraft>[],
    );
  }

  factory _NutritionSummary.fromMap(Map<String, dynamic> map) {
    final Map<String, dynamic> macros = _asStringMap(map['macros']);
    return _NutritionSummary(
      calories: _NutritionMacro.fromMap(map['calories']),
      protein: _NutritionMacro.fromMap(macros['protein']),
      carbs: _NutritionMacro.fromMap(macros['carbs']),
      fat: _NutritionMacro.fromMap(macros['fat']),
      total: double.tryParse('${map['total'] ?? 0}') ?? 0,
      foods: _parseFoods(map['foods']),
    );
  }
}

class FoodLogScreen extends StatefulWidget {
  const FoodLogScreen({super.key});

  @override
  State<FoodLogScreen> createState() => _FoodLogScreenState();
}

class _FoodLogScreenState extends State<FoodLogScreen> {
  final NetworkCaller _networkCaller = NetworkCaller();
  final TextEditingController _foodNameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  final List<_FoodDraft> _foods = <_FoodDraft>[];

  _NutritionSummary _summary = _NutritionSummary.empty();
  _NutritionSummary _target = _NutritionSummary.empty();

  bool _isFetching = true;
  bool _isSaving = false;
  String _selectedUnit = 'gm';
  String? _errorText;

  String get _todayDate => DateFormat('yyyy-MM-dd').format(DateTime.now());
  String get _todayDateTime =>
      DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
  String? get _userId => StorageService.userId;
  String? get _authorizationToken {
    final String? token = StorageService.token;
    if (token == null || token.isEmpty) {
      return null;
    }

    final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
    if (tokenType.isEmpty) {
      return 'Bearer $token';
    }
    return '${tokenType[0].toUpperCase()}${tokenType.substring(1)} $token';
  }

  @override
  void initState() {
    super.initState();
    _loadScreenData();
  }

  @override
  void dispose() {
    _foodNameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _loadScreenData() async {
    if (_userId == null || _userId!.isEmpty) {
      setState(() {
        _isFetching = false;
        _errorText = 'User not found. Please login again.';
      });
      return;
    }

    setState(() {
      _isFetching = true;
      _errorText = null;
    });

    await Future.wait(<Future<void>>[
      _fetchTodayNutrition(),
      _fetchSuggestedTarget(),
    ]);

    if (mounted) {
      setState(() => _isFetching = false);
    }
  }

  Future<void> _fetchTodayNutrition() async {
    final String? token = _authorizationToken;
    if (token == null) {
      _errorText = 'Authentication required. Please login again.';
      return;
    }

    final ResponseData response = await _networkCaller.getRequest(
      ApiEndpoints.showNutritionLogs,
      token: token,
      queryParams: <String, dynamic>{
        'user_id': _userId,
        'log_date': _todayDate,
      },
    );

    debugPrint(
      'Nutrition show request: ${ApiEndpoints.showNutritionLogs}?user_id=$_userId&log_date=$_todayDate',
    );
    debugPrint('Nutrition show success: ${response.isSuccess}');
    debugPrint('Nutrition show response: ${jsonEncode(response.responseData)}');

    if (!response.isSuccess) {
      _errorText = response.errorMessage.isEmpty
          ? 'Failed to load today nutrition log.'
          : response.errorMessage;
      return;
    }

    final Map<String, dynamic> root = _asStringMap(response.responseData);
    final Map<String, dynamic> nutrition = _asStringMap(root['nutrition']);
    final _NutritionSummary summary = _NutritionSummary.fromMap(nutrition);

    if (!mounted) {
      return;
    }

    setState(() {
      _summary = summary;
      _foods
        ..clear()
        ..addAll(summary.foods);
      _errorText = null;
    });
  }

  Future<void> _fetchSuggestedTarget() async {
    final String? token = _authorizationToken;
    if (token == null || _userId == null || _userId!.isEmpty) {
      return;
    }

    final ResponseData response = await _networkCaller.getRequest(
      ApiEndpoints.aiSuggestNutritionTarget(_userId!),
      token: token,
    );

    debugPrint(
      'Nutrition target request: ${ApiEndpoints.aiSuggestNutritionTarget(_userId!)}',
    );
    debugPrint('Nutrition target success: ${response.isSuccess}');
    debugPrint(
      'Nutrition target response: ${jsonEncode(response.responseData)}',
    );

    if (!response.isSuccess) {
      return;
    }

    final Map<String, dynamic> root = _asStringMap(response.responseData);
    final Map<String, dynamic> targetNutrition =
        _asStringMap(root['target_nutrition']);
    final Map<String, dynamic> macros = _asStringMap(targetNutrition['macros']);

    if (!mounted) {
      return;
    }

    setState(() {
      _target = _NutritionSummary(
        calories: _NutritionMacro.fromMap(targetNutrition['calories']),
        protein: _NutritionMacro.fromMap(macros['protein']),
        carbs: _NutritionMacro.fromMap(macros['carbs']),
        fat: _NutritionMacro.fromMap(macros['fat']),
        total: 0,
        foods: const <_FoodDraft>[],
      );
    });
  }

  void _addFood() {
    final String foodName = _foodNameController.text.trim();
    final String quantityText = _quantityController.text.trim();
    final num? quantity = num.tryParse(quantityText);

    if (foodName.isEmpty) {
      EasyLoading.showError('Food name is required.');
      return;
    }
    if (quantity == null || quantity <= 0) {
      EasyLoading.showError('Enter a valid quantity.');
      return;
    }

    setState(() {
      _foods.add(
        _FoodDraft(
          logId: null,
          food: foodName,
          quantity: quantity,
          unit: _selectedUnit,
        ),
      );
      _foodNameController.clear();
      _quantityController.clear();
    });
  }

  Future<void> _removeFood(int index) async {
    if (index < 0 || index >= _foods.length) {
      return;
    }

    final _FoodDraft food = _foods[index];
    if (food.logId == null || food.logId!.isEmpty) {
      setState(() {
        _foods.removeAt(index);
      });
      return;
    }

    final String? token = _authorizationToken;
    if (token == null) {
      EasyLoading.showError('Authentication required. Please login again.');
      return;
    }

    try {
      EasyLoading.show(
        status: 'Deleting food...',
        maskType: EasyLoadingMaskType.black,
      );

      final ResponseData response = await _networkCaller.deleteRequest(
        ApiEndpoints.deleteNutritionLog(food.logId!),
        token: token,
      );

      debugPrint(
        'Nutrition delete request: ${ApiEndpoints.deleteNutritionLog(food.logId!)}',
      );
      debugPrint('Nutrition delete success: ${response.isSuccess}');
      debugPrint(
        'Nutrition delete response: ${jsonEncode(response.responseData)}',
      );

      if (!response.isSuccess) {
        throw Exception(
          response.errorMessage.isEmpty
              ? 'Failed to delete nutrition log.'
              : response.errorMessage,
        );
      }

      await _fetchTodayNutrition();
      EasyLoading.showSuccess('Food deleted successfully.');
    } catch (e) {
      debugPrint('Nutrition delete error: $e');
      EasyLoading.showError('$e'.replaceFirst('Exception: ', ''));
    } finally {
      EasyLoading.dismiss();
    }
  }

  Future<void> _saveTodayNutrition() async {
    if (_isSaving) {
      return;
    }
    if (_userId == null || _userId!.isEmpty) {
      EasyLoading.showError('User not found. Please login again.');
      return;
    }
    if (_authorizationToken == null) {
      EasyLoading.showError('Authentication required. Please login again.');
      return;
    }
    if (_foods.isEmpty) {
      EasyLoading.showError('Add at least one food before saving.');
      return;
    }

    final Map<String, dynamic> body = <String, dynamic>{
      'user_id': _userId,
      'log_date': _todayDateTime,
      'foods': _foods.map((item) => item.toJson()).toList(),
    };

    debugPrint('Nutrition save payload: ${jsonEncode(body)}');

    try {
      setState(() => _isSaving = true);
      EasyLoading.show(
        status: 'Saving nutrition...',
        maskType: EasyLoadingMaskType.black,
      );

      final ResponseData response = await _networkCaller.postRequest(
        ApiEndpoints.nutritionLog,
        body: body,
        token: _authorizationToken,
      );

      debugPrint('Nutrition save success: ${response.isSuccess}');
      debugPrint(
          'Nutrition save response: ${jsonEncode(response.responseData)}');

      if (!response.isSuccess) {
        throw Exception(
          response.errorMessage.isEmpty
              ? 'Failed to save today nutrition.'
              : response.errorMessage,
        );
      }

      await _fetchTodayNutrition();
      EasyLoading.showSuccess('Today nutrition saved successfully.');
    } catch (e) {
      debugPrint('Nutrition save error: $e');
      EasyLoading.showError('$e'.replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
      EasyLoading.dismiss();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            _buildHeader(context),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadScreenData,
                child: _isFetching
                    ? const Center(child: CircularProgressIndicator())
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                        children: <Widget>[
                          _buildTitleSection(),
                          if (_errorText != null) _buildErrorCard(),
                          _buildCalorieCard(),
                          const SizedBox(height: 16),
                          _buildMacroProgressSection(),
                          const SizedBox(height: 16),
                          _buildMacroSummaryCards(),
                          const SizedBox(height: 20),
                          _buildAddFoodCard(),
                          const SizedBox(height: 20),
                          _buildFoodListCard(),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _saveTodayNutrition,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2B7FFF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              _isSaving ? 'Saving...' : 'Save Today\'s Nutrition',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE5E7EB)),
        ),
      ),
      child: Row(
        children: <Widget>[
          InkWell(
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.arrow_back_ios,
              size: 18,
              color: Color(0xFF495565),
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'Back to Habit',
            style: TextStyle(
              color: Color(0xFF495565),
              fontSize: 14,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(
          'Food Log',
          style: TextStyle(
            color: Color(0xFF101828),
            fontSize: 28,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Track foods for $_todayDate and compare them with the AI suggested target.',
          style: const TextStyle(
            color: Color(0xFF667085),
            fontSize: 14,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorCard() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFDA4AF)),
      ),
      child: Text(
        _errorText!,
        style: const TextStyle(
          color: Color(0xFFBE123C),
          fontSize: 13,
          fontFamily: 'Poppins',
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildCalorieCard() {
    final double target = _target.calories.value;
    final double current = _summary.calories.value;
    final double progress = target <= 0 ? 0 : (current / target).clamp(0, 1);
    final double remaining = target > current ? target - current : 0;

    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0F101828),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Text(
                'Daily Calorie Target',
                style: TextStyle(
                  color: Color(0xFF344054),
                  fontSize: 15,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF2F4F7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${_formatDouble(target)} ${_target.calories.unit}',
                  style: const TextStyle(
                    color: Color(0xFF101828),
                    fontSize: 13,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: const Color(0xFFF2F4F7),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFFFF6467)),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                '${_formatDouble(current)} / ${_formatDouble(target)} ${_summary.calories.unit}',
                style: const TextStyle(
                  color: Color(0xFF101828),
                  fontSize: 14,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                target <= 0
                    ? 'Target unavailable'
                    : '${_formatDouble(remaining)} kcal left',
                style: const TextStyle(
                  color: Color(0xFF667085),
                  fontSize: 13,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacroProgressSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0F101828),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          _buildMacroBar(
            label: 'Protein',
            current: _summary.protein.value,
            target: _target.protein.value,
            unit: _summary.protein.unit,
            color: const Color(0xFF0BA5A4),
          ),
          const SizedBox(height: 18),
          _buildMacroBar(
            label: 'Carbs',
            current: _summary.carbs.value,
            target: _target.carbs.value,
            unit: _summary.carbs.unit,
            color: const Color(0xFF2E90FA),
          ),
          const SizedBox(height: 18),
          _buildMacroBar(
            label: 'Fat',
            current: _summary.fat.value,
            target: _target.fat.value,
            unit: _summary.fat.unit,
            color: const Color(0xFFF79009),
          ),
        ],
      ),
    );
  }

  Widget _buildMacroBar({
    required String label,
    required double current,
    required double target,
    required String unit,
    required Color color,
  }) {
    final double progress = target <= 0 ? 0 : (current / target).clamp(0, 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF344054),
                fontSize: 14,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${_formatDouble(current)} / ${_formatDouble(target)} $unit',
              style: const TextStyle(
                color: Color(0xFF667085),
                fontSize: 13,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: const Color(0xFFF2F4F7),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildMacroSummaryCards() {
    return Row(
      children: <Widget>[
        Expanded(
          child: _buildSummaryCard(
            label: 'Protein',
            value: '${_formatDouble(_summary.protein.value)}g',
            backgroundColor: const Color(0xFFECFDF3),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryCard(
            label: 'Carbs',
            value: '${_formatDouble(_summary.carbs.value)}g',
            backgroundColor: const Color(0xFFEFF8FF),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryCard(
            label: 'Fat',
            value: '${_formatDouble(_summary.fat.value)}g',
            backgroundColor: const Color(0xFFFFFAEB),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String label,
    required String value,
    required Color backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF475467),
              fontSize: 12,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF101828),
              fontSize: 16,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddFoodCard() {
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFD0D5DD)),
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0F101828),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Add Food',
            style: TextStyle(
              color: Color(0xFF101828),
              fontSize: 16,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _foodNameController,
            decoration: InputDecoration(
              labelText: 'Food name',
              hintText: 'Rice, egg, apple',
              border: border,
              enabledBorder: border,
              focusedBorder: border.copyWith(
                borderSide: const BorderSide(color: Color(0xFF2B7FFF)),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _quantityController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Quantity',
                    hintText: '100',
                    border: border,
                    enabledBorder: border,
                    focusedBorder: border.copyWith(
                      borderSide: const BorderSide(color: Color(0xFF2B7FFF)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFD0D5DD)),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedUnit,
                      isExpanded: true,
                      items: const <String>[
                        'gm',
                        'ml',
                        'peace',
                        'pieces',
                        'cup',
                        'oz',
                      ].map((String unit) {
                        return DropdownMenuItem<String>(
                          value: unit,
                          child: Text(unit),
                        );
                      }).toList(),
                      onChanged: (String? value) {
                        if (value == null) {
                          return;
                        }
                        setState(() => _selectedUnit = value);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _addFood,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF101828),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Add Food Item',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodListCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0F101828),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              const Text(
                'Today\'s Foods',
                style: TextStyle(
                  color: Color(0xFF101828),
                  fontSize: 16,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${_foods.length} item${_foods.length == 1 ? '' : 's'}',
                style: const TextStyle(
                  color: Color(0xFF667085),
                  fontSize: 13,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_foods.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'No foods added for today yet.',
                style: TextStyle(
                  color: Color(0xFF667085),
                  fontSize: 14,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          else
            ..._foods.asMap().entries.map((MapEntry<int, _FoodDraft> entry) {
              final int index = entry.key;
              final _FoodDraft item = entry.value;
              return Container(
                margin: EdgeInsets.only(
                    bottom: index == _foods.length - 1 ? 0 : 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            item.food,
                            style: const TextStyle(
                              color: Color(0xFF101828),
                              fontSize: 14,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_formatQuantity(item.quantity)} ${item.unit}',
                            style: const TextStyle(
                              color: Color(0xFF667085),
                              fontSize: 13,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _removeFood(index),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  String _formatDouble(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(2);
  }

  String _formatQuantity(num value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    return value.toString();
  }
}
