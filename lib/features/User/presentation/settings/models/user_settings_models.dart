import 'package:flutter/material.dart';
import 'package:biovue/core/services/storage_service.dart';

class SettingsAccountItem {
  const SettingsAccountItem({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;
}

class SettingsDeviceItem {
  const SettingsDeviceItem({
    required this.name,
    required this.subtitle,
    required this.isConnected,
  });

  final String name;
  final String subtitle;
  final bool isConnected;
}

class SettingsNotificationItem {
  const SettingsNotificationItem({
    required this.title,
    required this.subtitle,
    required this.enabled,
  });

  final String title;
  final String subtitle;
  final bool enabled;

  SettingsNotificationItem copyWith({
    String? title,
    String? subtitle,
    bool? enabled,
  }) {
    return SettingsNotificationItem(
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      enabled: enabled ?? this.enabled,
    );
  }
}

class SettingsSecurityAction {
  const SettingsSecurityAction({
    required this.title,
    required this.subtitle,
    required this.trailingLabel,
    required this.icon,
    this.isDanger = false,
  });

  final String title;
  final String subtitle;
  final String trailingLabel;
  final IconData icon;
  final bool isDanger;
}

class UserPersonalDetail {
  final int? profileId;
  final int? medicalHistoryId;
  final String fullName;
  final String age;
  final String gender;
  final String heightCm;
  final String weightKg;
  final String activityLevel;
  final String primaryGoal;
  final String unitSystem;
  final String? profileImage;
  final String? location;
  final String? zipcode;

  // Lifestyle Metrics
  final String? bodyFat;
  final int? smokingStatus;
  final int? alcoholConsumption;
  final int? stressLevel;
  final int? dailyStep;
  final double? sleepHour;
  final String? waterConsumptionWeek;
  final String? overallDietQuality;
  final String? fastFoodFrequency;
  final String? strengthTrainingWeek;
  final String? workoutWeek;
  final int? isAthletic;
  final int? toned;
  final int? lean;
  final int? muscular;
  final int? curvyFit;

  // Medical History
  final int? diabetes;
  final int? highBloodPressure;
  final int? highCholesterol;
  final int? heartDisease;
  final int? asthma;
  final int? athritis;
  final int? depression;
  final int? anxiety;
  final int? sleepApnea;
  final int? thyroidIssue;
  final String? currentMedication;

  const UserPersonalDetail({
    this.profileId,
    this.medicalHistoryId,
    required this.fullName,
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.activityLevel,
    required this.primaryGoal,
    required this.unitSystem,
    this.profileImage,
    this.location,
    this.zipcode,
    this.bodyFat,
    this.smokingStatus,
    this.alcoholConsumption,
    this.stressLevel,
    this.dailyStep,
    this.sleepHour,
    this.waterConsumptionWeek,
    this.overallDietQuality,
    this.fastFoodFrequency,
    this.strengthTrainingWeek,
    this.workoutWeek,
    this.isAthletic,
    this.toned,
    this.lean,
    this.muscular,
    this.curvyFit,
    this.diabetes,
    this.highBloodPressure,
    this.highCholesterol,
    this.heartDisease,
    this.asthma,
    this.athritis,
    this.depression,
    this.anxiety,
    this.sleepApnea,
    this.thyroidIssue,
    this.currentMedication,
  });

  String get debugSummary {
    return 'UserPersonalDetail('
        'fullName: $fullName, '
        'age: $age, '
        'gender: $gender, '
        'heightCm: $heightCm, '
        'weightKg: $weightKg, '
        'location: ${location ?? "N/A"}, '
        'zipcode: ${zipcode ?? "N/A"}, '
        'primaryGoal: $primaryGoal'
        ')';
  }

  factory UserPersonalDetail.fromJson(Map<String, dynamic> json) {
    dynamic rawData = json['data'];
    Map<String, dynamic> data = {};

    if (rawData is List && rawData.isNotEmpty) {
      data = rawData[0] is Map<String, dynamic> ? rawData[0] : {};
    } else if (rawData is Map<String, dynamic>) {
      data = rawData;
    } else if (json['success'] == true && json['id'] != null) {
      // Case where the json itself is the user data
      data = json;
    }

    final profile =
        data['profile'] is Map<String, dynamic> ? data['profile'] : {};
    final user = data['user'] is Map<String, dynamic> ? data['user'] : {};

    debugPrint('UserPersonalDetail.fromJson: data keys = ${data.keys}');
    debugPrint('UserPersonalDetail.fromJson: profile = $profile');
    debugPrint('UserPersonalDetail.fromJson: user = $user');

    final fullName = user['name'] ?? data['name'] ?? '';
    debugPrint('UserPersonalDetail.fromJson: fullName found = $fullName');

    Map<String, dynamic> medical = {};
    final dynamic medicalRaw =
        data['medical_history'] ?? profile['medical_history'];

    if (medicalRaw is List && medicalRaw.isNotEmpty) {
      medical = medicalRaw.first is Map<String, dynamic>
          ? medicalRaw.first as Map<String, dynamic>
          : <String, dynamic>{};
    } else if (medicalRaw is Map<String, dynamic>) {
      medical = medicalRaw;
    }

    int? readFlag(String key) {
      final dynamic value = medical[key] ?? profile[key] ?? data[key];
      if (value is int) return value;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value);
      return null;
    }

    String? readString(String key) {
      final dynamic value = medical[key] ?? profile[key] ?? data[key];
      if (value == null) return null;
      final String text = value.toString().trim();
      return text.isEmpty ? null : text;
    }

    return UserPersonalDetail(
      profileId: profile['id'] is int
          ? profile['id'] as int
          : int.tryParse((profile['id'] ?? '').toString()),
      medicalHistoryId: medical['id'] is int
          ? medical['id'] as int
          : int.tryParse((medical['id'] ?? '').toString()),
      fullName: user['name'] ?? data['name'] ?? '',
      age: (profile['age'] ?? '').toString(),
      gender: profile['sex'] ?? 'Male',
      heightCm: (profile['height'] ?? '').toString(),
      weightKg: (profile['weight'] ?? '').toString(),
      activityLevel: 'Moderate',
      primaryGoal: profile['notes'] ?? '',
      unitSystem: _resolveUnitSystem(
        profile['unit_system'] ??
            profile['measurement_system'] ??
            data['unit_system'] ??
            data['measurement_system'],
      ),
      profileImage: profile['image'] ?? data['image_url'],
      location: profile['location'],
      zipcode: profile['zipcode']?.toString(),
      bodyFat: (profile['body_fat'] ?? '').toString(),
      smokingStatus: profile['smoking_status'],
      alcoholConsumption: profile['alcohol_consumption'],
      stressLevel: profile['stress_level'],
      dailyStep: profile['daily_step'],
      sleepHour: (profile['sleep_hour'] ?? 0.0).toDouble(),
      waterConsumptionWeek: profile['water_consumption_week']?.toString(),
      overallDietQuality: profile['overall_diet_quality'],
      fastFoodFrequency: profile['fast_food_frequency'],
      strengthTrainingWeek: profile['strength_training_week'],
      workoutWeek: profile['workout_week'],
      isAthletic: profile['is_athletic'],
      toned: profile['toned'],
      lean: profile['lean'],
      muscular: profile['muscular'],
      curvyFit: profile['curvy_fit'],
      diabetes: readFlag('diabetes'),
      highBloodPressure: readFlag('high_blood_pressure'),
      highCholesterol: readFlag('high_cholesterol'),
      heartDisease: readFlag('heart_disease'),
      asthma: readFlag('asthma'),
      athritis: readFlag('athritis'),
      depression: readFlag('depression'),
      anxiety: readFlag('anxiety'),
      sleepApnea: readFlag('sleep_apnea'),
      thyroidIssue: readFlag('thyroid_issue'),
      currentMedication: readString('current_medication'),
    );
  }

  static String _resolveUnitSystem(dynamic raw) {
    final String normalized = (raw ?? '').toString().trim().toLowerCase();
    if (normalized == 'imperial') {
      return 'Imperial';
    }
    if (normalized == 'metric') {
      return 'Metric';
    }

    final String? storedSystem = StorageService.measurementSystem;
    if ((storedSystem ?? '').trim().isNotEmpty) {
      return storedSystem!.trim();
    }

    return 'Metric';
  }

  UserPersonalDetail copyWith({
    int? profileId,
    int? medicalHistoryId,
    String? fullName,
    String? age,
    String? gender,
    String? heightCm,
    String? weightKg,
    String? activityLevel,
    String? primaryGoal,
    String? unitSystem,
    String? profileImage,
    String? location,
    String? zipcode,
    String? bodyFat,
    int? smokingStatus,
    int? alcoholConsumption,
    int? stressLevel,
    int? dailyStep,
    double? sleepHour,
    String? waterConsumptionWeek,
    String? overallDietQuality,
    String? fastFoodFrequency,
    String? strengthTrainingWeek,
    String? workoutWeek,
    int? isAthletic,
    int? toned,
    int? lean,
    int? muscular,
    int? curvyFit,
    int? diabetes,
    int? highBloodPressure,
    int? highCholesterol,
    int? heartDisease,
    int? asthma,
    int? athritis,
    int? depression,
    int? anxiety,
    int? sleepApnea,
    int? thyroidIssue,
    String? currentMedication,
  }) {
    return UserPersonalDetail(
      profileId: profileId ?? this.profileId,
      medicalHistoryId: medicalHistoryId ?? this.medicalHistoryId,
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      activityLevel: activityLevel ?? this.activityLevel,
      primaryGoal: primaryGoal ?? this.primaryGoal,
      unitSystem: unitSystem ?? this.unitSystem,
      profileImage: profileImage ?? this.profileImage,
      location: location ?? this.location,
      zipcode: zipcode ?? this.zipcode,
      bodyFat: bodyFat ?? this.bodyFat,
      smokingStatus: smokingStatus ?? this.smokingStatus,
      alcoholConsumption: alcoholConsumption ?? this.alcoholConsumption,
      stressLevel: stressLevel ?? this.stressLevel,
      dailyStep: dailyStep ?? this.dailyStep,
      sleepHour: sleepHour ?? this.sleepHour,
      waterConsumptionWeek: waterConsumptionWeek ?? this.waterConsumptionWeek,
      overallDietQuality: overallDietQuality ?? this.overallDietQuality,
      fastFoodFrequency: fastFoodFrequency ?? this.fastFoodFrequency,
      strengthTrainingWeek: strengthTrainingWeek ?? this.strengthTrainingWeek,
      workoutWeek: workoutWeek ?? this.workoutWeek,
      isAthletic: isAthletic ?? this.isAthletic,
      toned: toned ?? this.toned,
      lean: lean ?? this.lean,
      muscular: muscular ?? this.muscular,
      curvyFit: curvyFit ?? this.curvyFit,
      diabetes: diabetes ?? this.diabetes,
      highBloodPressure: highBloodPressure ?? this.highBloodPressure,
      highCholesterol: highCholesterol ?? this.highCholesterol,
      heartDisease: heartDisease ?? this.heartDisease,
      asthma: asthma ?? this.asthma,
      athritis: athritis ?? this.athritis,
      depression: depression ?? this.depression,
      anxiety: anxiety ?? this.anxiety,
      sleepApnea: sleepApnea ?? this.sleepApnea,
      thyroidIssue: thyroidIssue ?? this.thyroidIssue,
      currentMedication: currentMedication ?? this.currentMedication,
    );
  }
}

class SubscriptionPlan {
  const SubscriptionPlan({
    required this.name,
    required this.subtitle,
    required this.price,
    required this.period,
    required this.trailingNote,
    this.benefits = const <String>[],
    required this.isSelected,
  });

  final String name;
  final String subtitle;
  final String price;
  final String period;
  final String trailingNote;
  final List<String> benefits;
  final bool isSelected;

  SubscriptionPlan copyWith({bool? isSelected}) {
    return SubscriptionPlan(
      name: name,
      subtitle: subtitle,
      price: price,
      period: period,
      trailingNote: trailingNote,
      benefits: benefits,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}

class CurrentSubscriptionSummary {
  const CurrentSubscriptionSummary({
    required this.currentPlanLabel,
    required this.billingLabel,
    required this.planName,
    required this.statusLabel,
    required this.nextBillingLabel,
    required this.cancelLabel,
  });

  final String currentPlanLabel;
  final String billingLabel;
  final String planName;
  final String statusLabel;
  final String nextBillingLabel;
  final String cancelLabel;
}
