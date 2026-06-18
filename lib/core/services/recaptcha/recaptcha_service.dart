import 'package:biovue/core/services/recaptcha/recaptcha_config.dart';
import 'package:biovue/core/services/recaptcha/recaptcha_payload.dart';
import 'package:biovue/core/utils/logging/logger.dart';

import 'recaptcha_service_stub.dart'
    if (dart.library.html) 'recaptcha_service_web.dart' as platform;

class RecaptchaService {
  const RecaptchaService._();

  static Future<RecaptchaPayload?> createPayload({
    required String action,
  }) async {
    final String normalizedAction = _normalizeAction(action);
    if (normalizedAction.isEmpty) {
      return null;
    }

    if (!RecaptchaConfig.isConfigured) {
      AppLoggerHelper.debug(
        'reCAPTCHA v3 skipped because no site key is configured.',
      );
      return null;
    }

    final String? token = await platform.executeRecaptchaToken(
      siteKey: RecaptchaConfig.siteKey,
      action: normalizedAction,
      useEnterprise: RecaptchaConfig.useEnterprise,
      useRecaptchaNet: RecaptchaConfig.useRecaptchaNet,
    );

    final String trimmedToken = token?.trim() ?? '';
    if (trimmedToken.isEmpty) {
      return null;
    }

    return RecaptchaPayload(
      token: trimmedToken,
      action: normalizedAction,
    );
  }

  static String _normalizeAction(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }
}
