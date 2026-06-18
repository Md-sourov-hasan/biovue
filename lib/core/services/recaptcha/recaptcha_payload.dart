class RecaptchaPayload {
  const RecaptchaPayload({
    required this.token,
    required this.action,
  });

  final String token;
  final String action;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'recaptcha_token': token,
      'g-recaptcha-response': token,
      'recaptcha_action': action,
    };
  }

  static Map<String, dynamic> appendTo(
    Map<String, dynamic> body,
    RecaptchaPayload? payload,
  ) {
    if (payload == null || payload.token.trim().isEmpty) {
      return body;
    }

    return <String, dynamic>{
      ...body,
      ...payload.toJson(),
    };
  }
}
