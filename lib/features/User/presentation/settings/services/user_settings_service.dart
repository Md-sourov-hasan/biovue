import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/User/presentation/settings/models/user_settings_models.dart';
import 'package:http/http.dart' as http;

class UserSettingsService {
  static Future<UserPersonalDetail?> fetchProfile() async {
    try {
      final String? token = StorageService.token;
      if (token == null || token.isEmpty) {
        debugPrint("fetchProfile: Token is null or empty");
        return null;
      }

      final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();
      final String? userId = StorageService.userId;

      var headers = {
        'Accept': 'application/json',
        'Authorization': '$tokenType $token'
      };

      final String url = userId != null
          ? ApiEndpoints.getMyProfile(userId)
          : ApiEndpoints.profile;
      debugPrint('fetchProfile URL: $url');

      var request = http.Request('GET', Uri.parse(url));
      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();
      var responseBody = await response.stream.bytesToString();

      debugPrint('fetchProfile Status Code: ${response.statusCode}');
      debugPrint('fetchProfile Response Body: $responseBody');

      if (response.statusCode == 200) {
        final decoded = json.decode(responseBody);

        if (decoded is List) {
          if (decoded.isNotEmpty) {
            return UserPersonalDetail.fromJson(decoded.first);
          }
          return null;
        } else if (decoded is Map<String, dynamic>) {
          return UserPersonalDetail.fromJson(decoded);
        }
        return null;
      } else {
        debugPrint('fetchProfile Error: ${response.reasonPhrase}');
        return null;
      }
    } catch (e, stack) {
      debugPrint('fetchProfile Exception: $e');
      debugPrint('fetchProfile Stack: $stack');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> updateProfile({
    required UserPersonalDetail profile,
    String? imagePath,
  }) async {
    try {
      final String? token = StorageService.token;
      final String? userId = StorageService.userId;
      final String userType = StorageService.userType ?? 'individual';

      if (token == null || token.isEmpty) {
        debugPrint("updateProfile: Token is null or empty");
        return null;
      }

      final String url = ApiEndpoints.profile;
      debugPrint('updateProfile URL: $url');

      var request = http.MultipartRequest('POST', Uri.parse(url));

      Map<String, String> headers = {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };
      debugPrint('updateProfile Headers: $headers');

      Map<String, String> fields = {
        'user_id': userId ?? '',
        'user_type': userType,
        'unit': profile.unitSystem.trim().toLowerCase() == 'imperial'
            ? 'imperial'
            : 'metric',
        'age': profile.age,
        'sex': profile.gender,
        'height': profile.heightCm,
        'weight': profile.weightKg,
        'notes': profile.primaryGoal,
        'name': profile.fullName,
        'agreed_terms': '1',
        'location': profile.location ?? '',
        'zipcode': profile.zipcode ?? '',
        'body_fat': profile.bodyFat ?? '',
        'overall_diet_quality': profile.overallDietQuality ?? '',
        'fast_food_frequency': profile.fastFoodFrequency ?? '',
        'strength_training_week': profile.strengthTrainingWeek ?? '',
        'workout_week': profile.workoutWeek ?? '',
        'is_athletic': (profile.isAthletic ?? 0).toString(),
        'toned': (profile.toned ?? 0).toString(),
        'lean': (profile.lean ?? 0).toString(),
        'muscular': (profile.muscular ?? 0).toString(),
        'curvy_fit': (profile.curvyFit ?? 0).toString(),
      };

      if (profile.profileId != null) {
        fields['id'] = profile.profileId.toString();
      }
      if (profile.medicalHistoryId != null) {
        fields['medical_history_id'] = profile.medicalHistoryId.toString();
      }

      // Add medical history
      if (profile.diabetes != null)
        fields['diabetes'] = profile.diabetes.toString();
      if (profile.highBloodPressure != null)
        fields['high_blood_pressure'] = profile.highBloodPressure.toString();
      if (profile.highCholesterol != null)
        fields['high_cholesterol'] = profile.highCholesterol.toString();
      if (profile.heartDisease != null)
        fields['heart_disease'] = profile.heartDisease.toString();
      if (profile.asthma != null) fields['asthma'] = profile.asthma.toString();
      if (profile.athritis != null)
        fields['athritis'] = profile.athritis.toString();
      if (profile.depression != null)
        fields['depression'] = profile.depression.toString();
      if (profile.anxiety != null)
        fields['anxiety'] = profile.anxiety.toString();
      if (profile.sleepApnea != null)
        fields['sleep_apnea'] = profile.sleepApnea.toString();
      if (profile.thyroidIssue != null)
        fields['thyroid_issue'] = profile.thyroidIssue.toString();
      if (profile.currentMedication != null)
        fields['current_medication'] = profile.currentMedication!;

      // Add other lifestyle fields
      if (profile.smokingStatus != null)
        fields['smoking_status'] = profile.smokingStatus.toString();
      if (profile.alcoholConsumption != null)
        fields['alcohol_consumption'] = profile.alcoholConsumption.toString();
      if (profile.stressLevel != null)
        fields['stress_level'] = profile.stressLevel.toString();
      if (profile.dailyStep != null)
        fields['daily_step'] = profile.dailyStep.toString();
      if (profile.sleepHour != null)
        fields['sleep_hour'] = profile.sleepHour.toString();
      if (profile.waterConsumptionWeek != null)
        fields['water_consumption_week'] = profile.waterConsumptionWeek!;

      if (imagePath != null && imagePath.isNotEmpty) {
        request.files
            .add(await http.MultipartFile.fromPath('image', imagePath));
      }

      // Debug prints for all fields
      fields.forEach((key, value) {
        debugPrint('updateProfile field: $key = $value');
      });

      request.fields.addAll(fields);
      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();
      var responseBody = await response.stream.bytesToString();
      debugPrint('updateProfile Status Code: ${response.statusCode}');
      debugPrint('updateProfile Response Body: $responseBody');

      if (response.statusCode == 200) {
        return json.decode(responseBody);
      } else {
        return null;
      }
    } catch (e) {
      debugPrint('updateProfile Exception: $e');
      return null;
    }
  }
}
