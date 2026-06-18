import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/common/styles/global_text_style.dart';
import 'package:biovue/core/common/widgets/app_cached_network_image.dart';
import 'package:biovue/core/common/widgets/custom_button.dart';
import 'package:biovue/core/common/widgets/profile_placeholder_widgets.dart';
import 'package:biovue/core/common/widgets/shimmer.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/features/User/presentation/support/models/support_professional.dart';
import 'package:biovue/features/User/widgets/user_appbar.dart';
import 'package:biovue/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SupportProfileScreen extends StatelessWidget {
  const SupportProfileScreen({
    super.key,
    required this.coach,
  });

  final SupportProfessional coach;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SupportProfileController>(
      init: SupportProfileController(coach: coach)..fetchSupportDetails(),
      builder: (controller) {
        final String displayName = controller.detailName.isNotEmpty
            ? controller.detailName
            : coach.name;
        final String displayBio =
            controller.detailBio.isNotEmpty ? controller.detailBio : 'N/A';
        final String displayEmail =
            controller.detailEmail.isNotEmpty ? controller.detailEmail : 'N/A';
        final String displayStatus = controller.detailStatus.isNotEmpty
            ? controller.detailStatus
            : 'N/A';
        final String displayConnectedAt =
            controller.detailConnectedAt.isNotEmpty
                ? controller.detailConnectedAt
                : 'N/A';
        final bool isVerified = controller.isCoachVerified;

        return Scaffold(
          backgroundColor: const Color(0xFFF4F6F9),
          appBar: UserSectionAppBar(
            backLabel: 'Back to Dashboard',
            onBack: Get.back,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 20),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFBED2FF)),
                    ),
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          clipBehavior: Clip.none,
                          children: [
                            _ProfileImage(
                              isLoading: controller.isLoading,
                              imageUrl: controller.detailImage,
                              fallbackAsset: coach.imageAsset,
                            ),
                            if (isVerified)
                              Container(
                                height: 32,
                                width: 32,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0EB2C8),
                                  borderRadius: BorderRadius.circular(16),
                                  border:
                                      Border.all(color: Colors.white, width: 2),
                                ),
                                child: const Icon(
                                  LucideIcons.award,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: [
                            Text(
                              displayName,
                              style: appBoldStyle(
                                fontSize: 36 / 2,
                                lineHeight: 20,
                                color: AppColors.uiTitle,
                              ),
                            ),
                            if (isVerified)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDDF4FA),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.verified,
                                      size: 14,
                                      color: Color(0xFF03A9C9),
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      'VERIFIED',
                                      style: appSemiBoldStyle(
                                        fontSize: 12,
                                        lineHeight: 14,
                                        color: const Color(0xFF0199B8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          coach.role,
                          style: appBoldStyle(
                            fontSize: 32 / 2,
                            lineHeight: 18,
                            color: AppColors.subscriptionTitle,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          displayBio == 'N/A' ? 'N/A' : '"$displayBio"',
                          textAlign: TextAlign.center,
                          style: appRegularStyle(
                            fontSize: 15 / 1.2,
                            lineHeight: 22,
                            color: AppColors.uiMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ProfileDetailsCard(
                    isLoading: controller.isLoading,
                    email: displayEmail,
                    status: displayStatus,
                    connectedAt: displayConnectedAt,
                    onRetry: controller.fetchSupportDetails,
                  ),
                  const SizedBox(height: 12),
                  _BulletSectionCard(
                    title: 'Specialties',
                    icon: Icons.star,
                    items: coach.specialties,
                  ),
                  const SizedBox(height: 12),
                  _BulletSectionCard(
                    title: 'What this coach will do for you',
                    icon: Icons.adjust,
                    items: coach.coachActions,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF3F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: CustomAppButton(
                            text: coach.isConnected
                                ? 'Already Connected'
                                : 'Connect With This Coach',
                            onPressed: controller.connectToCoach,
                            fillColor: coach.isConnected
                                ? const Color(0xFF62737A)
                                : const Color(0xFF18A8AA),
                            textColor: Colors.white,
                            suffixIcon: null,
                            fontSize: 18 / 1.2,
                            radious: 12,
                            showShadow: false,
                          ),
                        ),
                        // const SizedBox(height: 12),
                        // InkWell(
                        //   onTap: () => Get.to(() => SupportMessagesScreen(
                        //         coach: coach,
                        //       )),
                        //   borderRadius: BorderRadius.circular(10),
                        //   child: Container(
                        //     width: double.infinity,
                        //     padding: const EdgeInsets.symmetric(vertical: 13),
                        //     decoration: BoxDecoration(
                        //       color: Colors.white,
                        //       borderRadius: BorderRadius.circular(10),
                        //     ),
                        //     child: Text(
                        //       'Pre-Hire Inquiries',
                        //       textAlign: TextAlign.center,
                        //       style: appMediumStyle(
                        //         fontSize: 16 / 1.2,
                        //         lineHeight: 18,
                        //         color: AppColors.uiTitle,
                        //       ),
                        //     ),
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class SupportProfileController extends GetxController {
  SupportProfileController({required this.coach});

  final SupportProfessional coach;
  final NetworkCaller _networkCaller = NetworkCaller();

  bool isLoading = true;
  bool isCoachVerified = false;
  String detailName = '';
  String detailEmail = '';
  String detailBio = '';
  String detailImage = '';
  String detailStatus = '';
  String detailConnectedAt = '';

  Future<void> fetchSupportDetails() async {
    isLoading = true;
    update();

    try {
      final String? authHeader = _authorizationToken;
      await Future.wait<void>([
        _loadSupportProfessionalDetails(authHeader),
        _loadVerificationStatus(authHeader),
      ]);

      isLoading = false;
      update();
    } catch (_) {
      isLoading = false;
      update();
    }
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

  Future<void> _loadSupportProfessionalDetails(String? authHeader) async {
    final response = await _networkCaller.getRequest(
      ApiEndpoints.supportDetails(coach.id),
      token: authHeader,
    );

    if (!response.isSuccess) {
      return;
    }

    final dynamic body = response.responseData;
    if (body is! Map) {
      return;
    }

    final Map<String, dynamic> json =
        body.map((key, value) => MapEntry(key.toString(), value));
    final Map<String, dynamic> data =
        _asStringMap(json['data']) ?? <String, dynamic>{};

    detailName = _readString(data['name']);
    detailEmail = _readString(data['email']);
    detailBio = _readString(data['bio']);
    detailImage = _readString(data['profile_image']);
    detailStatus = _readString(data['status']);
    detailConnectedAt = _readString(data['connected_at']);
  }

  Future<void> _loadVerificationStatus(String? authHeader) async {
    final String coachId = coach.id.trim();
    if (coachId.isEmpty ||
        authHeader == null ||
        int.tryParse(coachId) == null) {
      isCoachVerified = false;
      return;
    }

    final response = await _networkCaller.getRequest(
      ApiEndpoints.getMyProfile(coachId),
      token: authHeader,
    );

    if (!response.isSuccess) {
      isCoachVerified = false;
      return;
    }

    final Map<String, dynamic>? root = _asStringMap(response.responseData);
    final Map<String, dynamic>? data =
        _asStringMap(root?['data'] ?? root ?? <String, dynamic>{});
    if (data == null) {
      isCoachVerified = false;
      return;
    }

    final int? planId = _readInt(data['plan_id']);
    isCoachVerified = planId != null && planId > 0;
  }

  Future<void> connectToCoach() async {
    if (coach.isConnected) {
      Get.dialog(
        AlertDialog(
          title: const Text('Already Connected'),
          content: Text(
            'You are already connected with ${coach.name}.',
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    final token = StorageService.token?.trim();
    if (token == null || token.isEmpty) {
      EasyLoading.showError('Authentication required');
      return;
    }

    final int? professionId = int.tryParse(coach.id);
    EasyLoading.show(status: 'Connecting...');
    try {
      final response = await _networkCaller.postRequest(
        ApiEndpoints.getConnect,
        token: 'Bearer $token',
        body: <String, dynamic>{
          'profession_id': professionId ?? coach.id,
        },
      );

      if (!response.isSuccess) {
        final String message = response.errorMessage.trim().isNotEmpty
            ? response.errorMessage
            : 'Unable to connect';
        EasyLoading.dismiss();
        EasyLoading.showError(message, duration: const Duration(seconds: 2));
        return;
      }

      final dynamic body = response.responseData;
      String successMessage = 'Successfully connected';
      if (body is Map && body['message'] != null) {
        successMessage = body['message'].toString();
      }

      EasyLoading.dismiss();
      EasyLoading.showSuccess(successMessage);
      Get.offAllNamed(AppRoute.getuserSupportHub());
    } catch (_) {
      EasyLoading.dismiss();
      EasyLoading.showError(
        'Could not connect. Please try again.',
        duration: const Duration(seconds: 2),
      );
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
}

class _BulletSectionCard extends StatelessWidget {
  const _BulletSectionCard({
    required this.title,
    required this.icon,
    required this.items,
  });

  final String title;
  final IconData icon;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFBED2FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 28,
                width: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: AppColors.subscriptionTitle,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: appSemiBoldStyle(
                  fontSize: 34 / 2,
                  lineHeight: 20,
                  color: AppColors.uiTitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...items.map(
            (text) => Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 20,
                    color: AppColors.subscriptionTitle,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text,
                      style: appRegularStyle(
                        fontSize: 30 / 2,
                        lineHeight: 18,
                        color: const Color(0xFF334155),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileImage extends StatelessWidget {
  const _ProfileImage({
    required this.isLoading,
    required this.imageUrl,
    required this.fallbackAsset,
  });

  final bool isLoading;
  final String? imageUrl;
  final String fallbackAsset;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const _ProfileImageShimmer();
    }

    final String url = (imageUrl ?? '').trim();
    if (url.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AppCachedNetworkImage(
          imageUrl: url,
          width: 88,
          height: 88,
          fit: BoxFit.cover,
          placeholder: (_, __) => const _ProfileImageShimmer(),
          errorWidget: (context, imageUrl, error) {
            return const _ProfileImageFallback();
          },
        ),
      );
    }

    return AppProfileImageFrame(
      width: 88,
      height: 88,
      assetPath: fallbackAsset,
      borderRadius: BorderRadius.circular(16),
      backgroundColor: const Color(0xFFE5E9F0),
      iconColor: const Color(0xFF8A94A6),
      icon: Icons.person_rounded,
    );
  }
}

class _ProfileImageFallback extends StatelessWidget {
  const _ProfileImageFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E9F0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(
        Icons.person_rounded,
        color: Color(0xFF8A95A9),
        size: 28,
      ),
    );
  }
}

class _ProfileImageShimmer extends StatelessWidget {
  const _ProfileImageShimmer();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          color: AppColors.shimmerBase,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}

class _ProfileDetailsCard extends StatelessWidget {
  const _ProfileDetailsCard({
    required this.isLoading,
    required this.email,
    required this.status,
    required this.connectedAt,
    required this.onRetry,
  });

  final bool isLoading;
  final String email;
  final String status;
  final String connectedAt;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFBED2FF)),
      ),
      child: isLoading
          ? const _ProfileDetailsShimmer()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Professional Details',
                  style: appSemiBoldStyle(
                    fontSize: 15,
                    lineHeight: 18,
                    color: AppColors.uiTitle,
                  ),
                ),
                const SizedBox(height: 8),
                _DetailRow(label: 'Email', value: email),
                const SizedBox(height: 6),
                _DetailRow(label: 'Status', value: status),
                const SizedBox(height: 6),
                _DetailRow(label: 'Connected At', value: connectedAt),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: 120,
                    child: CustomAppButton(
                      text: 'Refresh',
                      onPressed: onRetry,
                      fillColor: const Color(0xFF18A8AA),
                      textColor: Colors.white,
                      suffixIcon: null,
                      fontSize: 13,
                      radious: 10,
                      showShadow: false,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 95,
          child: Text(
            label,
            style: appMediumStyle(
              fontSize: 12,
              lineHeight: 16,
              color: AppColors.uiMuted,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value.isNotEmpty ? value : 'N/A',
            style: appRegularStyle(
              fontSize: 12,
              lineHeight: 18,
              color: AppColors.uiTitle,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileDetailsShimmer extends StatelessWidget {
  const _ProfileDetailsShimmer();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 140,
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.shimmerBase,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            height: 12,
            decoration: BoxDecoration(
              color: AppColors.shimmerBase,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            height: 12,
            decoration: BoxDecoration(
              color: AppColors.shimmerBase,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 180,
            height: 12,
            decoration: BoxDecoration(
              color: AppColors.shimmerBase,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ],
      ),
    );
  }
}
