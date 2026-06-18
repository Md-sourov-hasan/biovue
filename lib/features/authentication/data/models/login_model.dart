import 'package:biovue/core/services/recaptcha/recaptcha_payload.dart';

class LoginRequestModel {
  const LoginRequestModel({
    required this.email,
    required this.password,
    this.recaptcha,
  });

  final String email;
  final String password;
  final RecaptchaPayload? recaptcha;

  Map<String, dynamic> toJson() {
    return RecaptchaPayload.appendTo(
      <String, dynamic>{
        'email': email,
        'password': password,
      },
      recaptcha,
    );
  }
}

class LoginResponseModel {
  const LoginResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  final bool success;
  final String message;
  final Map<String, dynamic>? data;

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      success: json['success'] == true,
      message: (json['message'] ?? '').toString(),
      data: json['data'] is Map<String, dynamic>
          ? json['data'] as Map<String, dynamic>
          : null,
    );
  }
}
