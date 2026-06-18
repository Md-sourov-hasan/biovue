import 'package:flutter_dotenv/flutter_dotenv.dart';

class RecaptchaConfig {
  const RecaptchaConfig._();

  static String? _readValue(String key) {
    if (!dotenv.isInitialized) {
      return null;
    }

    return dotenv.maybeGet(key)?.trim();
  }

  static String _firstNonEmpty(List<String> keys) {
    for (final String key in keys) {
      final String? value = _readValue(key);
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }
    return '';
  }

  static bool _readBool(
    List<String> keys, {
    bool defaultValue = false,
  }) {
    final String rawValue = _firstNonEmpty(keys).toLowerCase();
    if (rawValue.isEmpty) {
      return defaultValue;
    }

    switch (rawValue) {
      case '1':
      case 'true':
      case 'yes':
      case 'on':
        return true;
      case '0':
      case 'false':
      case 'no':
      case 'off':
        return false;
      default:
        return defaultValue;
    }
  }

  static String get siteKey => _firstNonEmpty(
        const <String>[
          'RECAPTCHA_SITE_KEY',
          'NEXT_PUBLIC_RECAPTCHA_SITE_KEY',
        ],
      );

  static bool get useEnterprise => _readBool(
        const <String>[
          'RECAPTCHA_USE_ENTERPRISE',
          'NEXT_PUBLIC_RECAPTCHA_USE_ENTERPRISE',
        ],
      );

  static bool get useRecaptchaNet => _readBool(
        const <String>[
          'RECAPTCHA_USE_RECAPTCHA_NET',
          'NEXT_PUBLIC_RECAPTCHA_USE_RECAPTCHA_NET',
        ],
      );

  static bool get isConfigured => siteKey.isNotEmpty;

  static String get scriptHost =>
      useRecaptchaNet ? 'www.recaptcha.net' : 'www.google.com';

  static String get scriptUrl =>
      'https://$scriptHost/recaptcha/api.js?render=$siteKey';
}
