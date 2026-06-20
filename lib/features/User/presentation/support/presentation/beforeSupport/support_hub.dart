import 'dart:async';

import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/common/widgets/common_appbar.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/common/widgets/profile_placeholder_widgets.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/controllers/plan/user_plan_access_controller.dart';
import 'package:biovue/features/User/presentation/menubar/user_menubar.dart';
import 'package:biovue/features/User/presentation/support/models/support_professional.dart';
import 'package:biovue/features/User/presentation/support/presentation/beforeSupport/support_profile.dart';
import 'package:biovue/core/models/user_model.dart';
import 'package:biovue/features/User/widgets/user_plan_feature_gate.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/controllers/messaging_controller.dart';
import 'package:biovue/features/Trainer/presentation/screens/message/presentation/screens/massage_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class UserSupportHubScreen extends StatelessWidget {
  const UserSupportHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final UserSupportHubController controller =
        Get.isRegistered<UserSupportHubController>()
            ? Get.find<UserSupportHubController>()
            : Get.put(UserSupportHubController());

    return GetBuilder<UserSupportHubController>(
      init: controller,
      builder: (controller) => controller.buildView(context),
    );
  }
}

class UserSupportHubController extends GetxController {
  final NetworkCaller _networkCaller = NetworkCaller();
  bool _isLoading = true;
  String? _errorMessage;
  List<SupportProfessional> _recommendations = const <SupportProfessional>[];
  String _selectedTab = 'Local'; // Local, Remote, Both
  String? _trendTitle;
  String? _trendDescription;
  bool _isConnectionsLoading = true;
  String? _connectionsError;
  List<_ConnectedProfessional> _connections = const <_ConnectedProfessional>[];
  Map<String, bool> _verifiedCoachStates = const <String, bool>{};

  Set<String> get _connectedIds => _connections
      .map((item) => item.id.trim())
      .where((id) => id.isNotEmpty)
      .toSet();

  void setTab(String tab) {
    if (_selectedTab != tab) {
      _selectedTab = tab;
      update();
    }
  }

  @override
  void onInit() {
    super.onInit();
    unawaited(_bootstrapSupportData());
  }

  Future<void> _bootstrapSupportData() async {
    final UserPlanAccessController planAccess =
        UserPlanAccessController.ensureRegistered();
    await planAccess.refreshIfNeeded();
    if (planAccess.isFeatureLocked(UserPlanFeature.support)) {
      if (isClosed) return;
      _isLoading = false;
      _isConnectionsLoading = false;
      update();
      return;
    }
    await _fetchRecommendations();
    await _fetchConnections();
  }

  Future<void> _fetchRecommendations() async {
    _isLoading = true;
    _errorMessage = null;
    _verifiedCoachStates = const <String, bool>{};
    update();

    try {
      final userId = StorageService.userId?.trim() ?? '';
      if (userId.isEmpty) {
        _isLoading = false;
        _errorMessage = 'User ID not found. Please login again.';
        update();
        return;
      }

      final response = await _networkCaller.getRequest(
        ApiEndpoints.recommendSupport(userId),
        timeoutSeconds: 120,
      );
      if (!response.isSuccess) {
        final String message = response.errorMessage.trim().isNotEmpty
            ? response.errorMessage
            : 'Failed to load recommendations';
        _isLoading = false;
        _errorMessage = message;
        update();
        return;
      }

      final dynamic body = response.responseData;
      if (body is! Map) {
        _isLoading = false;
        _errorMessage = 'Invalid response format';
        update();
        return;
      }

      final Map<String, dynamic> json =
          body.map((key, value) => MapEntry(key.toString(), value));
      final Map<String, dynamic> trend =
          _asStringMap(json['trend']) ?? <String, dynamic>{};
      final List<dynamic> suggestions = _extractSuggestionItems(json);
      debugPrint(
        '[SupportHub] Recommendation response keys: ${json.keys.toList()}',
      );
      debugPrint(
        '[SupportHub] Recommendation items found: ${suggestions.length}',
      );
      final List<SupportProfessional> mapped = suggestions
          .map((item) => _asStringMap(item))
          .whereType<Map<String, dynamic>>()
          .map(_mapSuggestionToProfessional)
          .toList();
      final List<SupportProfessional> resolved =
          _markConnectedRecommendations(mapped);

      _isLoading = false;
      _recommendations = resolved;
      _connections = _withResolvedConnectionRoles(_connections);
      _trendTitle = _readString(trend['topic']);
      _trendDescription = _readString(trend['description']);
      update();

      _fetchCoachVerificationStates(resolved);
    } catch (error) {
      debugPrint('[SupportHub] Recommendation fetch error: $error');
      _isLoading = false;
      _errorMessage = 'Unable to load recommendations. Please try again.';
      update();
    }
  }

  List<dynamic> _extractSuggestionItems(Map<String, dynamic> json) {
    final List<dynamic> collected = <dynamic>[];

    void addAllFrom(dynamic value) {
      if (value is List) {
        collected.addAll(value);
      }
    }

    addAllFrom(json['suggestions']);
    addAllFrom(json['onsite']);
    addAllFrom(json['remote']);
    addAllFrom(json['both']);

    final dynamic data = json['data'];
    if (collected.isEmpty && data is List) {
      collected.addAll(data);
    }

    return collected;
  }

  Future<void> _fetchConnections() async {
    _isConnectionsLoading = true;
    _connectionsError = null;
    update();

    try {
      final token = StorageService.token?.trim() ?? '';
      if (token.isEmpty) {
        _isConnectionsLoading = false;
        _connectionsError = 'Authentication required';
        update();
        return;
      }

      final response = await _networkCaller.getRequest(
        ApiEndpoints.getMyConnection,
        token: 'Bearer $token',
      );

      if (!response.isSuccess) {
        final String message = response.errorMessage.trim().isNotEmpty
            ? response.errorMessage
            : 'Failed to load connections';
        _isConnectionsLoading = false;
        _connectionsError = message;
        update();
        return;
      }

      final dynamic body = response.responseData;
      if (body is! Map) {
        _isConnectionsLoading = false;
        _connectionsError = 'Invalid response format';
        update();
        return;
      }

      final Map<String, dynamic> json =
          body.map((key, value) => MapEntry(key.toString(), value));
      final List<dynamic> data =
          json['data'] is List ? json['data'] as List : <dynamic>[];

      final List<_ConnectedProfessional> mapped = data
          .map((item) => _asStringMap(item))
          .whereType<Map<String, dynamic>>()
          .map(
            (item) => _ConnectedProfessional(
              id: _readString(item['id']),
              name: _readString(item['name']),
              email: _readString(item['email']),
              imageUrl: _readString(item['image_url']),
              role: _connectedRoleLabel(_readString(item['id'])),
              status: 'Active',
            ),
          )
          .toList();

      _isConnectionsLoading = false;
      _connections = _withResolvedConnectionRoles(mapped);
      _recommendations = _markConnectedRecommendations(_recommendations);
      update();

      _enrichConnectionsWithDetails(mapped);
    } catch (_) {
      _isConnectionsLoading = false;
      _connectionsError = 'Unable to load connections.';
      update();
    }
  }

  Future<void> _enrichConnectionsWithDetails(
      List<_ConnectedProfessional> base) async {
    if (base.isEmpty) return;

    final String token = StorageService.token?.trim() ?? '';
    final String? authHeader = token.isNotEmpty ? 'Bearer $token' : null;

    try {
      final List<_ConnectedProfessional> updated = await Future.wait(
        base.map((item) async {
          final response = await _networkCaller.getRequest(
            ApiEndpoints.supportDetails(item.id),
            token: authHeader,
          );

          if (!response.isSuccess) return item;
          final dynamic body = response.responseData;
          if (body is! Map) return item;
          final Map<String, dynamic> json =
              body.map((key, value) => MapEntry(key.toString(), value));
          final Map<String, dynamic> data =
              _asStringMap(json['data']) ?? <String, dynamic>{};

          return item.copyWith(
            email: _readString(data['email']),
            imageUrl: _readString(data['profile_image']),
          );
        }),
      );

      if (isClosed) return;
      _connections = updated;
      update();
    } catch (_) {
      // Keep base list if enrichment fails.
    }
  }

  Map<String, dynamic>? _asStringMap(dynamic value) {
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

  String _readString(dynamic value) {
    if (value == null) return '';
    final String text = value.toString().trim();
    return text == 'null' ? '' : text;
  }

  int? _readInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString().trim());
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

  double? _readDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  List<String> _readStringList(dynamic value) {
    if (value is List) {
      return value
          .map((item) => item?.toString().trim() ?? '')
          .where((item) => item.isNotEmpty && item != 'null')
          .toList();
    }
    return const <String>[];
  }

  SupportProfessional _mapSuggestionToProfessional(
      Map<String, dynamic> suggestion) {
    final Map<String, dynamic> professional =
        _asStringMap(suggestion['professional']) ?? <String, dynamic>{};
    final Map<String, dynamic> profile =
        _asStringMap(professional['profile']) ?? <String, dynamic>{};

    final String id = _readString(professional['id']).isNotEmpty
        ? _readString(professional['id'])
        : _readString(suggestion['professional_id']);
    final String name = _readString(professional['name']).isNotEmpty
        ? _readString(professional['name'])
        : 'Unknown';
    final String professionType = _readString(
      professional['profession_type'] ?? suggestion['professional_type'],
    );
    final String priority = _readString(suggestion['priority']);
    final bool isHigh = priority.toLowerCase() == 'high';
    final double? relevanceScore = _readDouble(suggestion['relevance_score']);
    final String rating = relevanceScore == null
        ? '4.9'
        : (relevanceScore / 20).clamp(0, 5).toStringAsFixed(1);

    return SupportProfessional(
      id: id.isNotEmpty ? id : 'unknown',
      name: name,
      role: _formatRole(professionType),
      imageAsset: _imageForProfession(professionType),
      rating: rating,
      quote: _readString(suggestion['match_reason']).isNotEmpty
          ? _readString(suggestion['match_reason'])
          : 'Recommended for you based on your profile.',
      priorityLabel: _formatPriorityLabel(priority),
      priorityIsHigh: isHigh,
      isConnected: false,
      specialties: _readStringList(profile['specialties']),
      coachActions: _readStringList(profile['services']),
    );
  }

  String _formatRole(String professionType) {
    final String raw = professionType.trim();
    if (raw.isEmpty) return 'PROFESSIONAL';
    return raw.replaceAll('_', ' ').toUpperCase();
  }

  String _formatPriorityLabel(String priority) {
    final String normalized = priority.trim();
    if (normalized.isEmpty) return 'RECOMMENDED';
    return '${normalized.toUpperCase()} PRIORITY';
  }

  String _imageForProfession(String professionType) {
    switch (professionType.trim().toLowerCase()) {
      case 'trainer_coach':
        return 'assets/images/banner2.jpg';
      case 'supplement_supplier':
        return 'assets/images/banner3.jpg';
      default:
        return '';
    }
  }

  Future<void> _fetchCoachVerificationStates(
      List<SupportProfessional> source) async {
    final String? authHeader = _authorizationToken;
    if (authHeader == null || source.isEmpty) {
      return;
    }

    final List<String> ids = source
        .map((coach) => coach.id.trim())
        .where((id) => id.isNotEmpty && int.tryParse(id) != null)
        .toSet()
        .toList();

    if (ids.isEmpty) {
      return;
    }

    try {
      final List<MapEntry<String, bool>> verificationEntries =
          await Future.wait<MapEntry<String, bool>>(
        ids.map((id) async {
          final response = await _networkCaller.getRequest(
            ApiEndpoints.getMyProfile(id),
            token: authHeader,
          );

          if (!response.isSuccess) {
            return MapEntry<String, bool>(id, false);
          }

          final Map<String, dynamic>? root =
              _asStringMap(response.responseData);
          final Map<String, dynamic>? data =
              _asStringMap(root?['data'] ?? root ?? <String, dynamic>{});
          final int? planId = _readInt(data?['plan_id']);
          return MapEntry<String, bool>(id, planId != null && planId > 0);
        }),
      );

      if (isClosed) return;
      _verifiedCoachStates = Map<String, bool>.fromEntries(
        verificationEntries,
      );
      update();
    } catch (_) {
      // Keep recommendation cards visible without verified badges.
    }
  }

  bool _isCoachVerified(String coachId) =>
      _verifiedCoachStates[coachId.trim()] ?? false;

  String _connectedRoleLabel(String professionalId) {
    final String id = professionalId.trim();
    final SupportProfessional? match = _recommendations
        .where((item) => item.id.trim() == id)
        .cast<SupportProfessional?>()
        .firstWhere((item) => item != null, orElse: () => null);
    final String role = (match?.role ?? '').toLowerCase();
    if (role.contains('trainer')) return 'Primary Coach';
    if (role.contains('nutrition')) return 'Nutrition Specialist';
    if (role.contains('physician')) return 'Primary Physician';
    if (role.contains('supplier')) return 'Supplement Specialist';
    return 'Support Professional';
  }

  List<_ConnectedProfessional> _withResolvedConnectionRoles(
      List<_ConnectedProfessional> source) {
    return source
        .map((item) => item.copyWith(role: _connectedRoleLabel(item.id)))
        .toList();
  }

  List<SupportProfessional> _markConnectedRecommendations(
      List<SupportProfessional> source) {
    final Set<String> connected = _connectedIds;
    return source.map((coach) {
      final bool isConnected = connected.contains(coach.id.trim());
      if (coach.isConnected == isConnected) return coach;
      return SupportProfessional(
        id: coach.id,
        name: coach.name,
        role: coach.role,
        imageAsset: coach.imageAsset,
        rating: coach.rating,
        quote: coach.quote,
        priorityLabel: isConnected ? 'ALREADY CONNECTED' : coach.priorityLabel,
        priorityIsHigh: isConnected ? false : coach.priorityIsHigh,
        isConnected: isConnected,
        specialties: coach.specialties,
        coachActions: coach.coachActions,
      );
    }).toList();
  }

  Widget buildView(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.supportScaffoldBg,
      appBar: const GlobalAppBar(
        showMenuIcon: true,
        showUserActions: true,
        hasNotification: false,
      ),
      drawer: const UserMenuBar(selectedIndex: 7),
      body: SafeArea(
        child: UserPlanFeatureGate(
          feature: UserPlanFeature.support,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Support',
                  style: appBoldStyle(
                    fontSize: 34 / 2,
                    lineHeight: 24,
                    color: AppColors.uiTitle,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Get personalized help based on your health data',
                  style: appRegularStyle(
                    fontSize: 13,
                    lineHeight: 18,
                    color: AppColors.uiMuted,
                  ),
                ),
                if ((_trendTitle ?? '').isNotEmpty ||
                    (_trendDescription ?? '').isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _TrendCard(
                    title: _trendTitle ?? '',
                    description: _trendDescription ?? '',
                  ),
                ],

                const SizedBox(height: 18),
                _buildOverlappingAvatars(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      LucideIcons.sparkles,
                      color: AppColors.supportExploreHeader,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'OTHER PROFESSIONALS YOU MAY EXPLORE',
                      style: appBoldStyle(
                        fontSize: 12,
                        lineHeight: 16,
                        color: AppColors.supportExploreHeader,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Based on your health data and projections, these professionals can help you most right now.',
                  style: appRegularStyle(
                    fontSize: 13,
                    lineHeight: 18,
                    color: AppColors.supportExploreSubtext,
                  ),
                ),
                const SizedBox(height: 16),
                _buildTabs(),
                const SizedBox(height: 16),
                ..._buildRecommendationList(),
                const SizedBox(height: 16),
                Text(
                  'Your support team',
                  style: appSemiBoldStyle(
                    fontSize: 16,
                    lineHeight: 20,
                    color: AppColors.uiTitle,
                  ),
                ),
                const SizedBox(height: 8),
                ..._buildConnectionsList(),
                const SizedBox(height: 18),
                _buildBrowseSection(),
                const SizedBox(height: 18),
                _buildKickstartJourneyCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverlappingAvatars() {
    return SizedBox(
      height: 32,
      child: Stack(
        children: [
          _buildAvatarPositioned('assets/images/banner3.jpg', 32, isPlaceholder: false),
          _buildAvatarPositioned('assets/images/Profile.jpg', 16, isPlaceholder: false),
          _buildAvatarPositioned('', 0, isPlaceholder: true),
        ],
      ),
    );
  }

  Widget _buildAvatarPositioned(String asset, double left, {required bool isPlaceholder}) {
    return Positioned(
      left: left,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          color: isPlaceholder ? Colors.white : null,
          image: isPlaceholder
              ? null
              : DecorationImage(
                  image: AssetImage(asset),
                  fit: BoxFit.cover,
                  colorFilter: const ColorFilter.mode(
                    Colors.grey,
                    BlendMode.saturation,
                  ),
                ),
        ),
        child: isPlaceholder
            ? const Icon(
                Icons.person_outline,
                color: AppColors.supportAvatarIcon,
                size: 20,
              )
            : null,
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.supportTabBackground, // Light grayish-blue background
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _buildTabItem('Local'),
          _buildTabItem('Remote'),
          _buildTabItem('Both'),
        ],
      ),
    );
  }

  Widget _buildTabItem(String title) {
    final bool isSelected = _selectedTab == title;
    return Expanded(
      child: GestureDetector(
        onTap: () => setTab(title),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: appSemiBoldStyle(
              fontSize: 14,
              lineHeight: 18,
              color: isSelected ? AppColors.supportTabSelected : AppColors.uiMuted,
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildRecommendationList() {
    if (_isLoading) {
      return List<Widget>.generate(
        3,
        (index) => const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: _RecommendedCoachCardShimmer(),
        ),
      );
    }

    if (_errorMessage != null) {
      return <Widget>[
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.supportCardBorder),
          ),
          child: Column(
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 32),
              const SizedBox(height: 8),
              Text(
                _errorMessage ?? 'Unable to load recommendations.',
                textAlign: TextAlign.center,
                style: appRegularStyle(
                  fontSize: 13,
                  lineHeight: 18,
                  color: AppColors.uiMuted,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: 140,
                child: CustomAppButton(
                  text: 'Retry',
                  onPressed: _fetchRecommendations,
                  fillColor: AppColors.supportPrimaryTeal,
                  textColor: Colors.white,
                  suffixIcon: null,
                  fontSize: 14,
                  radious: 10,
                  showShadow: false,
                ),
              ),
            ],
          ),
        ),
      ];
    }

    if (_recommendations.isEmpty) {
      return <Widget>[
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.supportEmptyBg, // Light blue background
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              const Icon(Icons.group_off_outlined, color: AppColors.supportEmptyIcon, size: 32),
              const SizedBox(height: 8),
              Text(
                'No $_selectedTab Professionals Found',
                style: appSemiBoldStyle(
                  fontSize: 15,
                  lineHeight: 20,
                  color: AppColors.uiTitle,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Try selecting another option or check back later.',
                textAlign: TextAlign.center,
                style: appRegularStyle(
                  fontSize: 13,
                  lineHeight: 18,
                  color: AppColors.uiMuted,
                ),
              ),
            ],
          ),
        ),
      ];
    }

    return _recommendations
        .map(
          (coach) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _RecommendedCoachCard(
              coach: coach,
              isVerified: _isCoachVerified(coach.id),
              onViewProfile: () {
                Get.to(() => SupportProfileScreen(coach: coach));
              },
            ),
          ),
        )
        .toList();
  }

  List<Widget> _buildConnectionsList() {
    if (_isConnectionsLoading) {
      return List<Widget>.generate(
        2,
        (index) => const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: _ConnectedProfessionalCardShimmer(),
        ),
      );
    }

    if (_connectionsError != null) {
      return <Widget>[
        Text(
          _connectionsError ?? 'Unable to load connections.',
          style: appRegularStyle(
            fontSize: 13,
            lineHeight: 18,
            color: AppColors.uiMuted,
          ),
        ),
      ];
    }

    if (_connections.isEmpty) {
      return <Widget>[
        Align(
          alignment: Alignment.center,
          child: Text(
            'No connected professionals yet.',
            style: appRegularStyle(
              fontSize: 13,
              lineHeight: 18,
              color: AppColors.uiMuted,
            ),
          ),
        ),
      ];
    }

    return _connections
        .map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ConnectedProfessionalCard(
              data: item,
              onMessageTap: () => _openSupportChat(item),
              onShareGoalTap: () => _shareGoalWithCoach(item),
            ),
          ),
        )
        .toList();
  }

  void _openSupportChat(_ConnectedProfessional item) {
    if (!Get.isRegistered<MessagingController>()) {
      Get.put(MessagingController());
    }

    final int userId = int.tryParse(item.id) ?? 0;
    final UserModel user = UserModel(
      id: userId,
      name: item.name.isNotEmpty ? item.name : 'User',
      email: item.email.isNotEmpty ? item.email : 'N/A',
      status: true,
      termsAccepted: 0,
      userType: 'professional',
      createdAt: '',
      updatedAt: '',
      imageUrl: item.imageUrl.isNotEmpty ? item.imageUrl : null,
      profile: null,
      medicalHistory: null,
    );

    Get.to(() => MassageDetailsScreen(user: user));
  }

  Future<void> _shareGoalWithCoach(_ConnectedProfessional item) async {
    if (!Get.isRegistered<MessagingController>()) {
      Get.put(MessagingController());
    }

    final int userId = int.tryParse(item.id) ?? 0;
    if (userId <= 0) {
      EasyLoading.showError('We could not share your update right now.');
      return;
    }

    final MessagingController messagingController =
        Get.find<MessagingController>();
    final bool sent = await messagingController.sendMessage(
      userId,
      'Hi ${item.name}, I have updated my goals. Please review and guide me on next steps.',
    );

    if (sent) {
      EasyLoading.showSuccess(
        'Your goal update was sent to ${item.name}.',
      );
      _openSupportChat(item);
    }
  }

  Widget _buildBrowseSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Browse all professionals',
              style: appSemiBoldStyle(
                fontSize: 16,
                lineHeight: 20,
                color: AppColors.uiTitle,
              ),
            ),
            const Spacer(),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: AppColors.supportCardBorder.withOpacity(0.5)),
              ),
              child: const Icon(
                Icons.chevron_left,
                size: 18,
                color: AppColors.uiMuted,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(color: AppColors.supportCardBorder.withOpacity(0.5)),
              ),
              child: const Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.uiMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Discover expert help across the BioVue network.',
          style: appRegularStyle(
            fontSize: 13,
            lineHeight: 18,
            color: AppColors.uiMuted,
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildBrowseCard(
                name: 'test Supplier',
                role: 'TRAINER COACH',
                imageAsset: '',
                rating: '4.3',
                isPlaceholder: true,
                buttonText: 'View Profile',
              ),
              const SizedBox(width: 12),
              _buildBrowseCard(
                name: 'Nutritionist User',
                role: 'NUTRITIONIST',
                imageAsset: 'assets/images/Profile.jpg',
                rating: '3.8',
                isPlaceholder: false,
                buttonText: 'View Profile',
              ),
              const SizedBox(width: 12),
              _buildBrowseCard(
                name: 'Supplement Supplier',
                role: 'SUPPLEMENT SUPPLIER',
                imageAsset: 'assets/images/banner3.jpg',
                rating: '3.0',
                isPlaceholder: false,
                buttonText: 'View Shop',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBrowseCard({
    required String name,
    required String role,
    required String imageAsset,
    required String rating,
    required bool isPlaceholder,
    required String buttonText,
  }) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.supportCardBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.rectangle,
              borderRadius: BorderRadius.circular(12),
              color: isPlaceholder ? AppColors.supportFrameBg : null,
              image: isPlaceholder
                  ? null
                  : DecorationImage(
                      image: AssetImage(imageAsset),
                      fit: BoxFit.cover,
                      colorFilter: const ColorFilter.mode(
                        Colors.grey,
                        BlendMode.saturation,
                      ),
                    ),
            ),
            child: isPlaceholder
                ? const Icon(
                    Icons.person_outline,
                    color: AppColors.supportFrameIcon,
                    size: 28,
                  )
                : null,
          ),
          const SizedBox(height: 12),
          Text(
            role,
            style: appBoldStyle(
              fontSize: 10,
              color: AppColors.supportExploreHeader,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: appBoldStyle(
              fontSize: 14,
              color: AppColors.uiTitle,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.star,
                color: Colors.orange,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                rating,
                style: appBoldStyle(
                  fontSize: 12,
                  color: AppColors.uiTitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.supportBrowseButtonBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  buttonText,
                  style: appMediumStyle(
                    fontSize: 12,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_forward,
                  color: Colors.white,
                  size: 12,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKickstartJourneyCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.supportCardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: const BoxDecoration(
              color: AppColors.supportTabSelected,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kickstart Your Health Journey',
                  style: appBoldStyle(
                    fontSize: 16,
                    lineHeight: 20,
                    color: AppColors.uiTitle,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Expert support accelerates progress! Use BioVue to connect with professionals, build core habits, and unlock highly personalized health insights.',
                  style: appRegularStyle(
                    fontSize: 13,
                    lineHeight: 18,
                    color: AppColors.uiMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _TrendCard extends StatelessWidget {
  const _TrendCard({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.supportTrendBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.supportTrendBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.isNotEmpty ? title : "Today's trend",
            style: appSemiBoldStyle(
              fontSize: 14,
              lineHeight: 18,
              color: AppColors.uiTitle,
            ),
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              description,
              style: appRegularStyle(
                fontSize: 12,
                lineHeight: 18,
                color: AppColors.supportTrendText,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RecommendedCoachCard extends StatelessWidget {
  const _RecommendedCoachCard({
    required this.coach,
    required this.isVerified,
    required this.onViewProfile,
  });

  final SupportProfessional coach;
  final bool isVerified;
  final VoidCallback onViewProfile;

  @override
  Widget build(BuildContext context) {
    final badgeBackground = coach.isConnected
        ? AppColors.supportBadgeConnectedBg
        : coach.priorityIsHigh
            ? AppColors.supportBadgeHighBg
            : AppColors.supportBadgeNormalBg;
    final badgeTextColor = coach.isConnected
        ? AppColors.supportBadgeConnectedText
        : coach.priorityIsHigh
            ? AppColors.supportBadgeHighText
            : AppColors.supportBadgeNormalText;
    final buttonColor =
        coach.isConnected ? AppColors.supportButtonConnected : AppColors.supportPrimaryTeal;
    final String buttonText =
        coach.isConnected ? 'View Profile (Connected)' : 'View Profile';

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.supportCardBorder),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AppProfileImageFrame(
                    width: 54,
                    height: 54,
                    assetPath: coach.imageAsset,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  if (isVerified)
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: Container(
                        height: 22,
                        width: 22,
                        decoration: BoxDecoration(
                          color: AppColors.supportVerifiedBadgeBg,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.verified_rounded,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            coach.role,
                            style: appBoldStyle(
                              fontSize: 11,
                              lineHeight: 14,
                              color: AppColors.subscriptionTitle,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBackground,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            coach.priorityLabel,
                            style: appMediumStyle(
                              fontSize: 11,
                              lineHeight: 12,
                              color: badgeTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      coach.name,
                      style: appSemiBoldStyle(
                        fontSize: 16,
                        lineHeight: 20,
                        color: AppColors.uiTitle,
                      ),
                    ),
                    if (isVerified) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.supportVerifiedBoxBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.verified,
                              size: 14,
                              color: AppColors.supportVerifiedBoxIcon,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'VERIFIED',
                              style: appSemiBoldStyle(
                                fontSize: 11,
                                lineHeight: 12,
                                color: AppColors.supportVerifiedBoxText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      '"${coach.quote}"',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: appRegularStyle(
                        fontSize: 12,
                        lineHeight: 18,
                        color: AppColors.uiMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: CustomAppButton(
              text: buttonText,
              onPressed: onViewProfile,
              fillColor: buttonColor,
              textColor: Colors.white,
              suffixIcon: Icons.arrow_forward,
              fontSize: 16 / 1.2,
              radious: 10,
              showShadow: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendedCoachCardShimmer extends StatelessWidget {
  const _RecommendedCoachCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.supportCardBorder),
      ),
      child: AppShimmer(
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppColors.shimmerBase,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            height: 12,
                            width: 90,
                            decoration: BoxDecoration(
                              color: AppColors.shimmerBase,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            height: 16,
                            width: 72,
                            decoration: BoxDecoration(
                              color: AppColors.shimmerBase,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 16,
                        width: 160,
                        decoration: BoxDecoration(
                          color: AppColors.shimmerBase,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 12,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.shimmerBase,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.shimmerBase,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConnectedProfessional {
  const _ConnectedProfessional({
    required this.id,
    required this.name,
    required this.email,
    required this.imageUrl,
    required this.role,
    required this.status,
  });

  final String id;
  final String name;
  final String email;
  final String imageUrl;
  final String role;
  final String status;

  _ConnectedProfessional copyWith({
    String? email,
    String? imageUrl,
    String? role,
  }) {
    return _ConnectedProfessional(
      id: id,
      name: name,
      email: email ?? this.email,
      imageUrl: imageUrl ?? this.imageUrl,
      role: role ?? this.role,
      status: status,
    );
  }
}

class _ConnectedProfessionalCard extends StatelessWidget {
  const _ConnectedProfessionalCard({
    required this.data,
    required this.onMessageTap,
    required this.onShareGoalTap,
  });

  final _ConnectedProfessional data;
  final VoidCallback onMessageTap;
  final VoidCallback onShareGoalTap;

  @override
  Widget build(BuildContext context) {
    final String name = data.name.isNotEmpty ? data.name : 'N/A';
    final String status = data.status.isNotEmpty ? data.status : 'N/A';
    final bool hasImage = data.imageUrl.trim().isNotEmpty;
    final String role =
        data.role.trim().isNotEmpty ? data.role : 'Support Professional';

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.supportCardBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              AppProfileImageFrame(
                width: 52,
                height: 52,
                imageUrl: hasImage ? data.imageUrl : null,
                borderRadius: BorderRadius.circular(10),
                backgroundColor: AppColors.supportFrameBg,
                iconColor: AppColors.supportFrameIcon,
                icon: Icons.person_rounded,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: appSemiBoldStyle(
                        fontSize: 18,
                        lineHeight: 20,
                        color: AppColors.uiTitle,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      role,
                      style: appRegularStyle(
                        fontSize: 13,
                        lineHeight: 16,
                        color: AppColors.uiMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          height: 8,
                          width: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.supportOnlineDot,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          status,
                          style: appMediumStyle(
                            fontSize: 12,
                            lineHeight: 14,
                            color: AppColors.supportActiveStatusText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onMessageTap,
                  child: Container(
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.supportTabSelected,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Message Coach',
                          style: appBoldStyle(
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          LucideIcons.messageSquare,
                          color: Colors.white,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Get.snackbar(
                      'Disconnect',
                      'You are disconnecting from this professional.',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  },
                  child: Container(
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: AppColors.supportTabSelected.withOpacity(0.3),
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Disconnect',
                          style: appBoldStyle(
                            fontSize: 14,
                            color: AppColors.supportTabSelected,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.check,
                          color: AppColors.supportTabSelected,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConnectedProfessionalCardShimmer extends StatelessWidget {
  const _ConnectedProfessionalCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.supportCardBorder),
      ),
      child: AppShimmer(
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.shimmerBase,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 140,
                    height: 14,
                    decoration: BoxDecoration(
                      color: AppColors.shimmerBase,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 180,
                    height: 12,
                    decoration: BoxDecoration(
                      color: AppColors.shimmerBase,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 70,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.shimmerBase,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
