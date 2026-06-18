import 'package:biovue/core/utils/logging/logger.dart';

Future<String?> executeRecaptchaToken({
  required String siteKey,
  required String action,
  required bool useEnterprise,
  required bool useRecaptchaNet,
}) async {
  AppLoggerHelper.debug(
    'reCAPTCHA v3 skipped on this platform '
    '(action="$action", siteKeyProvided=${siteKey.trim().isNotEmpty}, '
    'enterprise=$useEnterprise, recaptchaNet=$useRecaptchaNet).',
  );
  return null;
}
