class UserModel {
  final int id;
  final String name;
  final String email;
  final String? emailVerifiedAt;
  final String? otpExpireAt;
  final bool status;
  final int termsAccepted;
  final int? planId;
  final String userType;
  final String? professionType;
  final String createdAt;
  final String updatedAt;
  final String? imageUrl;
  final ProfileModel? profile;
  final MedicalHistoryModel? medicalHistory;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.emailVerifiedAt,
    this.otpExpireAt,
    required this.status,
    required this.termsAccepted,
    this.planId,
    required this.userType,
    this.professionType,
    required this.createdAt,
    required this.updatedAt,
    this.imageUrl,
    this.profile,
    this.medicalHistory,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? profileJson = _asStringMap(json['profile']);
    final ProfileModel? parsedProfile =
        profileJson != null ? ProfileModel.fromJson(profileJson) : null;

    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      emailVerifiedAt: json['email_verified_at'],
      otpExpireAt: json['otp_expire_at'],
      status: json['status'] == true || json['status'] == 1,
      termsAccepted: json['terms_accepted'] ?? 0,
      planId: json['plan_id'],
      userType: json['user_type'] ?? '',
      professionType: json['profession_type'],
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      imageUrl: _firstNonEmptyString(<dynamic>[
        json['image_url'],
        profileJson?['image'],
        profileJson?['current_image'],
      ]),
      profile: parsedProfile,
      medicalHistory: json['medical_history'] != null
          ? MedicalHistoryModel.fromJson(json['medical_history'])
          : null,
    );
  }

  static String? _firstNonEmptyString(List<dynamic> values) {
    for (final dynamic value in values) {
      final String normalized = (value ?? '').toString().trim();
      if (normalized.isNotEmpty && normalized.toLowerCase() != 'null') {
        return normalized;
      }
    }
    return null;
  }

  static Map<String, dynamic>? _asStringMap(dynamic value) {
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
}

class ProfileModel {
  final int id;
  final int userId;
  final int? age;
  final String? sex;
  final int? height;
  final int? weight;
  final String? location;
  final String? image;

  ProfileModel({
    required this.id,
    required this.userId,
    this.age,
    this.sex,
    this.height,
    this.weight,
    this.location,
    this.image,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      age: json['age'],
      sex: json['sex'],
      height: json['height'],
      weight: json['weight'],
      location: json['location'],
      image: json['image'],
    );
  }
}

class MedicalHistoryModel {
  final int id;
  final int userId;
  final int diabetes;
  final int highBloodPressure;
  final String? currentMedication;

  MedicalHistoryModel({
    required this.id,
    required this.userId,
    required this.diabetes,
    required this.highBloodPressure,
    this.currentMedication,
  });

  factory MedicalHistoryModel.fromJson(Map<String, dynamic> json) {
    return MedicalHistoryModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      diabetes: json['diabetes'] ?? 0,
      highBloodPressure: json['high_blood_pressure'] ?? 0,
      currentMedication: json['current_medication'],
    );
  }
}
