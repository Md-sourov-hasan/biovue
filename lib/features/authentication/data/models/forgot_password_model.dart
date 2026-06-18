import 'package:biovue/core/services/recaptcha/recaptcha_payload.dart';

class ForgotPasswordRequestModel {
  const ForgotPasswordRequestModel({
    required this.email,
    this.recaptcha,
  });

  final String email;
  final RecaptchaPayload? recaptcha;

  Map<String, dynamic> toJson() {
    return RecaptchaPayload.appendTo(
      <String, dynamic>{
        'email': email,
      },
      recaptcha,
    );
  }
}

class ForgotPasswordResponseModel {
  const ForgotPasswordResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  final bool success;
  final String message;
  final ForgotPasswordDataModel? data;

  factory ForgotPasswordResponseModel.fromJson(Map<String, dynamic> json) {
    return ForgotPasswordResponseModel(
      success: json['success'] == true,
      message: (json['message'] ?? '').toString(),
      data: json['data'] is Map<String, dynamic>
          ? ForgotPasswordDataModel.fromJson(
              json['data'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}

class ForgotPasswordDataModel {
  const ForgotPasswordDataModel({
    required this.email,
    this.otpLength,
  });

  final String email;
  final int? otpLength;

  factory ForgotPasswordDataModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawOtpLength = json['otp_length'] ?? json['otpLength'];
    return ForgotPasswordDataModel(
      email: (json['email'] ?? '').toString(),
      otpLength: rawOtpLength is num
          ? rawOtpLength.toInt()
          : int.tryParse('$rawOtpLength'),
    );
  }
}
