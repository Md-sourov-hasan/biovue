// import 'package:flutter/foundation.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class StorageService {
//   // Constants for preference keys
//   static const String _tokenKey = 'token';
//   static const String _tokenTypeKey = 'token_type';
//   static const String _idKey = 'userId';
//   static const String _roleKey = 'role';
//   static const String _planIdKey = 'plan_id';
//   static const String _planNameKey = 'plan_name';
//   static const String _planDurationKey = 'plan_duration';
//   static const String _professionTypeKey = 'profession_type';
//   static const String _chatLastReadPrefix = 'chat_last_read_';

//   // Singleton instance for SharedPreferences
//   static SharedPreferences? _preferences;

//   // Initialize SharedPreferences (call this during app startup)
//   static Future<void> init() async {
//     _preferences = await SharedPreferences.getInstance();
//   }

//   // Check if a token exists in local storage
//   static bool hasToken() {
//     final token = _preferences?.getString(_tokenKey);
//     return token != null;
//   }

//   // Save complete login data to local storage
//   static Future<void> saveLoginData({
//     required String token,
//     required String tokenType,
//     required String id,
//     required String role,
//     required String planId,
//     required String planName,
//     required String planDuration,
//     String? professionType,
//   }) async {
//     debugPrint('━━━━ SAVING LOGIN DATA TO STORAGE ━━━━');
//     debugPrint('Saving token: ${token.substring(0, 10)}...');
//     debugPrint('Saving token_type: $tokenType');
//     debugPrint('Saving id: $id');
//     debugPrint('Saving role: $role');
//     debugPrint('Saving plan_id: $planId');
//     debugPrint('Saving plan_name: $planName');
//     debugPrint('Saving plan_duration: $planDuration');
//     debugPrint('Saving profession_type: $professionType');

//     await _preferences?.setString(_tokenKey, token);
//     await _preferences?.setString(_tokenTypeKey, tokenType);
//     await _preferences?.setString(_idKey, id);
//     await _preferences?.setString(_roleKey, role);
//     await _preferences?.setString(_planIdKey, planId);
//     await _preferences?.setString(_planNameKey, planName);
//     if (professionType != null) {
//       await _preferences?.setString(_professionTypeKey, professionType);
//     }

//     debugPrint('✓ All login data saved successfully');
//   }

//   // Save the token and user ID to local storage (legacy method for backward compatibility)
//   static Future<void> saveToken(String token, String id) async {
//     await _preferences?.setString(_tokenKey, token);
//     await _preferences?.setString(_idKey, id);
//   }

//   // Remove all stored data (for logout)
//   static Future<void> logoutUser() async {
//     debugPrint('━━━━ CLEARING ALL STORED DATA ━━━━');
//     await _preferences?.remove(_tokenKey);
//     await _preferences?.remove(_tokenTypeKey);
//     await _preferences?.remove(_idKey);
//     await _preferences?.remove(_roleKey);
//     await _preferences?.remove(_planIdKey);
//     await _preferences?.remove(_planNameKey);
//     await _preferences?.remove(_professionTypeKey);
//     final prefs = _preferences;
//     if (prefs != null) {
//       for (final key in prefs.getKeys()) {
//         if (key.startsWith(_chatLastReadPrefix)) {
//           await prefs.remove(key);
//         }
//       }
//     }
//     debugPrint('✓ All stored data cleared');
//     // Navigate to the login screen
//     // Get.offAllNamed('/login');
//   }

//   // Getters for all stored values
//   static String? get token => _preferences?.getString(_tokenKey);
//   static String? get tokenType => _preferences?.getString(_tokenTypeKey);
//   static String? get userId => _preferences?.getString(_idKey);
//   static String? get role => _preferences?.getString(_roleKey);
//   static String? get planId => _preferences?.getString(_planIdKey);
//   static String? get planName => _preferences?.getString(_planNameKey);
//   static String? get professionType =>
//       _preferences?.getString(_professionTypeKey);

//   static Future<void> saveLastReadMessageId({
//     required int chatUserId,
//     required int messageId,
//   }) async {
//     await _preferences?.setInt('$_chatLastReadPrefix$chatUserId', messageId);
//   }

//   static int getLastReadMessageId(int chatUserId) {
//     return _preferences?.getInt('$_chatLastReadPrefix$chatUserId') ?? 0;
//   }

//   // Debug method to print all stored data
//   static void debugPrintStorageData() {
//     debugPrint('━━━━ STORED DATA ━━━━');
//     debugPrint('token: ${token?.substring(0, 10) ?? "null"}...');
//     debugPrint('token_type: $tokenType');
//     debugPrint('userId: $userId');
//     debugPrint('role: $role');
//     debugPrint('planId: $planId');
//     debugPrint('planName: $planName');
//     debugPrint('professionType: $professionType');
//   }
// }

import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/network_caller.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _tokenKey = 'token';
  static const String _tokenTypeKey = 'token_type';
  static const String _idKey = 'userId';
  static const String _roleKey = 'role';
  static const String _planIdKey = 'plan_id';
  static const String _planNameKey = 'plan_name';
  static const String _planDurationKey = 'plan_duration';
  static const String _planActivatedAtMillisKey = 'plan_activated_at_ms';
  static const String _professionTypeKey = 'profession_type';
  static const String _userTypeKey = 'user_type';
  static const String _profileCompletedKey = 'is_profile_completed';
  static const String _chatLastReadPrefix = 'chat_last_read_';
  static const String _pendingPlanIdKey = 'pending_plan_id';
  static const String _pendingPlanBillingKey = 'pending_plan_billing';
  static const String _pendingPlanIsFreeKey = 'pending_plan_is_free';
  static const String _pendingPlanIsCustomKey = 'pending_plan_is_custom';
  static const String _pendingPlanTypeKey = 'pending_plan_type';
  static const String _pendingPlanDurationKey = 'pending_plan_duration';
  static const String _measurementSystemKey = 'measurement_system';
  static const String _cameraAccessGrantedKey = 'camera_access_granted';
  static const String _galleryAccessGrantedKey = 'gallery_access_granted';
  static const String _landingIntroSeenKey = 'landing_intro_seen';

  static SharedPreferences? _preferences;

  /// Initialize prefs
  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  /// Check token
  static bool hasToken() {
    return _preferences?.getString(_tokenKey) != null;
  }

  /// Save login data
  static Future<void> saveLoginData({
    required String token,
    required String tokenType,
    required String id,
    required String role,
    required String planId,
    required String planName,
    required int planDuration,
    String? professionType,
    String? userType,
    String? profileCompletedMessage,
  }) async {
    final String normalizedPlanId = planId.trim();
    await _preferences?.setString(_tokenKey, token);
    await _preferences?.setString(_tokenTypeKey, tokenType);
    await _preferences?.setString(_idKey, id);
    await _preferences?.setString(_roleKey, role);
    await _preferences?.setString(_planIdKey, normalizedPlanId);
    await _preferences?.setString(_planNameKey, planName);

    /// THIS WAS MISSING
    await _preferences?.setInt(_planDurationKey, planDuration);
    final SharedPreferences? prefs = _preferences;
    if (prefs != null) {
      final int? storedActivatedAt = prefs.getInt(_planActivatedAtMillisKey);
      final bool hasPlan = normalizedPlanId.isNotEmpty &&
          normalizedPlanId != 'null' &&
          normalizedPlanId != '0';
      if (!hasPlan) {
        await prefs.remove(_planActivatedAtMillisKey);
      } else if (storedActivatedAt == null || storedActivatedAt <= 0) {
        await prefs.setInt(
          _planActivatedAtMillisKey,
          DateTime.now().millisecondsSinceEpoch,
        );
      }
    }

    if (professionType != null) {
      await _preferences?.setString(_professionTypeKey, professionType);
    }
    if (userType != null) {
      await _preferences?.setString(_userTypeKey, userType);
    }
    if (profileCompletedMessage != null) {
      await _preferences?.setString(
        _profileCompletedKey,
        profileCompletedMessage,
      );
    }

    debugPrint('✓ Login data saved');
  }

  static Future<void> savePlanData({
    required String planId,
    String? planName,
    int? planDuration,
    DateTime? activatedAt,
  }) async {
    final SharedPreferences? prefs = _preferences;
    if (prefs == null) return;

    final String normalizedPlanId = planId.trim();
    final String previousPlanId = (prefs.getString(_planIdKey) ?? '').trim();
    if (normalizedPlanId.isNotEmpty) {
      await prefs.setString(_planIdKey, normalizedPlanId);
      final bool planChanged = previousPlanId != normalizedPlanId;
      final int? storedActivatedAt = prefs.getInt(_planActivatedAtMillisKey);
      if (activatedAt != null || planChanged || storedActivatedAt == null) {
        await prefs.setInt(
          _planActivatedAtMillisKey,
          (activatedAt ?? DateTime.now()).millisecondsSinceEpoch,
        );
      }
    }
    if (planName != null) {
      await prefs.setString(_planNameKey, planName.trim());
    }
    if (planDuration != null) {
      await prefs.setInt(_planDurationKey, planDuration);
    }
  }

  static Future<void> clearPlanData() async {
    await _preferences?.remove(_planIdKey);
    await _preferences?.remove(_planNameKey);
    await _preferences?.remove(_planDurationKey);
    await _preferences?.remove(_planActivatedAtMillisKey);
  }

  /// Logout
  static Future<void> logoutUser() async {
    final prefs = _preferences;
    final String? authorizationToken = _authorizationToken;

    if (authorizationToken != null) {
      try {
        final response = await NetworkCaller().postRequest(
          ApiEndpoints.signOut,
          token: authorizationToken,
          sendBodyWhenNull: false,
        );
        if (!response.isSuccess) {
          debugPrint('Logout API failed: ${response.errorMessage}');
        } else {
          final dynamic data = response.responseData;
          final String message = data is Map<String, dynamic>
              ? (data['message']?.toString().trim() ?? '')
              : '';
          if (message.isNotEmpty) {
            debugPrint('Logout API success: $message');
          }
        }
      } catch (e) {
        debugPrint('Logout API error: $e');
      }
    }

    if (prefs == null) return;

    await prefs.clear();
    debugPrint('✓ Logout completed and local data cleared');
  }

  /// Getters
  static String? get token => _preferences?.getString(_tokenKey);
  static String? get tokenType => _preferences?.getString(_tokenTypeKey);
  static String? get userId => _preferences?.getString(_idKey);
  static String? get role => _preferences?.getString(_roleKey);
  static String? get planId => _preferences?.getString(_planIdKey);
  static String? get planName => _preferences?.getString(_planNameKey);
  static int get planDuration => _preferences?.getInt(_planDurationKey) ?? 0;
  static DateTime? get planActivatedAt {
    final int? millis = _preferences?.getInt(_planActivatedAtMillisKey);
    if (millis == null || millis <= 0) {
      return null;
    }
    return DateTime.fromMillisecondsSinceEpoch(millis);
  }

  static String? get professionType =>
      _preferences?.getString(_professionTypeKey);
  static String? get userType => _preferences?.getString(_userTypeKey);
  static String? get profileCompletedMessage =>
      _preferences?.getString(_profileCompletedKey);
  static int? get pendingPlanId => _preferences?.getInt(_pendingPlanIdKey);
  static String? get pendingPlanBilling =>
      _preferences?.getString(_pendingPlanBillingKey);
  static bool? get pendingPlanIsFree =>
      _preferences?.getBool(_pendingPlanIsFreeKey);
  static bool? get pendingPlanIsCustom =>
      _preferences?.getBool(_pendingPlanIsCustomKey);
  static String? get measurementSystem =>
      _preferences?.getString(_measurementSystemKey);
  static bool get cameraAccessGranted =>
      _preferences?.getBool(_cameraAccessGrantedKey) ?? false;
  static bool get galleryAccessGranted =>
      _preferences?.getBool(_galleryAccessGrantedKey) ?? false;
  static bool get hasSeenLandingIntro =>
      _preferences?.getBool(_landingIntroSeenKey) ?? false;

  static bool requiresProfileCompletion() {
    final String completion =
        (profileCompletedMessage ?? '').toString().trim().toLowerCase();
    return completion.contains('incomplete');
  }

  static bool shouldRouteToCameraAccess({
    String? userType,
    String? professionType,
  }) {
    if (!requiresProfileCompletion()) return false;
    final String normalizedUserType =
        (userType ?? StorageService.userType ?? '').trim().toLowerCase();
    final String normalizedProfession =
        (professionType ?? StorageService.professionType ?? '')
            .trim()
            .toLowerCase();
    final bool isIndividual = normalizedUserType == 'individual';
    final bool noProfession =
        normalizedProfession.isEmpty || normalizedProfession == 'null';
    return isIndividual && noProfession;
  }

  static String? get _authorizationToken {
    final String? rawToken = token;
    if (rawToken == null || rawToken.trim().isEmpty) {
      return null;
    }

    final String rawTokenType = (tokenType ?? 'Bearer').trim();
    if (rawTokenType.isEmpty) {
      return 'Bearer ${rawToken.trim()}';
    }

    final String normalizedTokenType =
        '${rawTokenType[0].toUpperCase()}${rawTokenType.substring(1)}';
    return '$normalizedTokenType ${rawToken.trim()}';
  }

  static Future<void> setProfileCompletedMessage(String? message) async {
    final prefs = _preferences;
    if (prefs == null) return;
    final String normalized = (message ?? '').trim();
    if (normalized.isEmpty) {
      await prefs.remove(_profileCompletedKey);
    } else {
      await prefs.setString(_profileCompletedKey, normalized);
    }
  }

  static Map<String, dynamic>? get pendingPlan {
    final prefs = _preferences;
    if (prefs == null) return null;
    final bool? isFree = prefs.getBool(_pendingPlanIsFreeKey);
    final bool? isCustom = prefs.getBool(_pendingPlanIsCustomKey);
    final String? billing = prefs.getString(_pendingPlanBillingKey);
    final int? planId = prefs.getInt(_pendingPlanIdKey);
    final String? planType = prefs.getString(_pendingPlanTypeKey);
    if (isFree == null &&
        isCustom == null &&
        billing == null &&
        planId == null &&
        planType == null) {
      return null;
    }
    return <String, dynamic>{
      'plan_id': planId,
      'billing_cycle': billing,
      'is_free': isFree ?? false,
      'is_custom': isCustom ?? false,
      'plan_type': planType,
      'duration': prefs.getInt(_pendingPlanDurationKey),
    };
  }

  static Future<void> savePendingPlan({
    required int? planId,
    required String billingCycle,
    required bool isFree,
    required bool isCustom,
    String? planType,
    int? duration,
  }) async {
    final prefs = _preferences;
    if (prefs == null) return;
    if (planId != null) {
      await prefs.setInt(_pendingPlanIdKey, planId);
    } else {
      await prefs.remove(_pendingPlanIdKey);
    }
    if (planType != null && planType.trim().isNotEmpty) {
      await prefs.setString(_pendingPlanTypeKey, planType.trim());
    } else {
      await prefs.remove(_pendingPlanTypeKey);
    }
    await prefs.setString(_pendingPlanBillingKey, billingCycle);
    await prefs.setBool(_pendingPlanIsFreeKey, isFree);
    await prefs.setBool(_pendingPlanIsCustomKey, isCustom);
    if (duration != null && duration > 0) {
      await prefs.setInt(_pendingPlanDurationKey, duration);
    } else {
      await prefs.remove(_pendingPlanDurationKey);
    }
  }

  static Future<void> clearPendingPlan() async {
    final prefs = _preferences;
    if (prefs == null) return;
    await prefs.remove(_pendingPlanIdKey);
    await prefs.remove(_pendingPlanBillingKey);
    await prefs.remove(_pendingPlanIsFreeKey);
    await prefs.remove(_pendingPlanIsCustomKey);
    await prefs.remove(_pendingPlanTypeKey);
    await prefs.remove(_pendingPlanDurationKey);
  }

  static Future<void> savePlanActivatedAt(DateTime value) async {
    final SharedPreferences? prefs = _preferences;
    if (prefs == null) return;
    await prefs.setInt(_planActivatedAtMillisKey, value.millisecondsSinceEpoch);
  }

  static Future<void> saveMeasurementSystem(String system) async {
    final prefs = _preferences;
    if (prefs == null) return;
    final String normalized = system.trim();
    if (normalized.isEmpty) {
      await prefs.remove(_measurementSystemKey);
      return;
    }

    await prefs.setString(_measurementSystemKey, normalized);
  }

  static Future<void> saveCameraAccessGranted(bool granted) async {
    final prefs = _preferences;
    if (prefs == null) return;
    await prefs.setBool(_cameraAccessGrantedKey, granted);
  }

  static Future<void> saveGalleryAccessGranted(bool granted) async {
    final prefs = _preferences;
    if (prefs == null) return;
    await prefs.setBool(_galleryAccessGrantedKey, granted);
  }

  static Future<void> saveLandingIntroSeen(bool seen) async {
    final prefs = _preferences;
    if (prefs == null) return;
    await prefs.setBool(_landingIntroSeenKey, seen);
  }

  /// Chat read tracking
  static Future<void> saveLastReadMessageId({
    required int chatUserId,
    required int messageId,
  }) async {
    await _preferences?.setInt('$_chatLastReadPrefix$chatUserId', messageId);
  }

  static int getLastReadMessageId(int chatUserId) {
    return _preferences?.getInt('$_chatLastReadPrefix$chatUserId') ?? 0;
  }

  // Debug method to print all stored data
  static void debugPrintStorageData() {
    debugPrint('━━━━ STORED DATA ━━━━');
    debugPrint('token: ${token?.substring(0, 10) ?? "null"}...');
    debugPrint('token_type: $tokenType');
    debugPrint('userId: $userId');
    debugPrint('role: $role');
    debugPrint('planId: $planId');
    debugPrint('planName: $planName');
    debugPrint('planDuration: $planDuration');
    debugPrint('professionType: $professionType');
  }
}
