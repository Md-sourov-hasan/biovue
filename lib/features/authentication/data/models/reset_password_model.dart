class ResetPasswordRequestModel {
  final String email;
  final String otp;
  final String newPassword;
  final String confirmPassword;

  ResetPasswordRequestModel({
    required this.email,
    required this.otp,
    required this.newPassword,
    required this.confirmPassword,
  });

  Map<String, dynamic> toJson() => {
        'email': email,
        'otp': otp,
        'new_password': newPassword,
        'new_password_confirmation': confirmPassword,
      };
}

class ResetPasswordResponseModel {
  final bool success;
  final String message;
  final dynamic data;

  ResetPasswordResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory ResetPasswordResponseModel.fromJson(Map<String, dynamic> json) {
    return ResetPasswordResponseModel(
      success: json['success'] == true,
      message: json['message'] ?? 'Password reset successfully',
      data: json['data'],
    );
  }
}
