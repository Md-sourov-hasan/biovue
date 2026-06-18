import 'package:biovue/core/services/recaptcha/recaptcha_payload.dart';

class RegisterRequestModel {
  const RegisterRequestModel({
    required this.name,
    required this.email,
    required this.password,
    required this.confirmPassword,
    required this.role,
    required this.userType,
    this.professionType,
    required this.termsAccepted,
    this.recaptcha,
  });

  final String name;
  final String email;
  final String password;
  final String confirmPassword;
  final String role;
  final String userType;
  final String? professionType;
  final bool termsAccepted;
  final RecaptchaPayload? recaptcha;

  Map<String, dynamic> toJson() {
    return RecaptchaPayload.appendTo(
      <String, dynamic>{
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': confirmPassword,
        'role': role,
        'user_type': userType,
        'terms_accepted': termsAccepted,
        if (professionType != null && professionType!.trim().isNotEmpty)
          'profession_type': professionType,
      },
      recaptcha,
    );
  }
}

class RegisterResponseModel {
  const RegisterResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  final bool success;
  final String message;
  final RegisterUserModel? data;

  factory RegisterResponseModel.fromJson(Map<String, dynamic> json) {
    return RegisterResponseModel(
      success: json['success'] == true,
      message: (json['message'] ?? '').toString(),
      data: json['data'] is Map<String, dynamic>
          ? RegisterUserModel.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}

class RegisterUserModel {
  const RegisterUserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    required this.userType,
    this.professionType,
  });

  final int id;
  final String email;
  final String name;
  final String role;
  final String userType;
  final String? professionType;

  factory RegisterUserModel.fromJson(Map<String, dynamic> json) {
    return RegisterUserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      email: (json['email'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
      userType: (json['user_type'] ?? '').toString(),
      professionType: json['profession_type']?.toString(),
    );
  }
}

class RegisterProfessionOption {
  const RegisterProfessionOption({
    required this.label,
    required this.apiValue,
  });

  final String label;
  final String apiValue;
}
