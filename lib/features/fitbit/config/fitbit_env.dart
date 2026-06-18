import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class FitbitEnv {
  const FitbitEnv._();

  static String? _readValue(String key) {
    if (!dotenv.isInitialized) {
      return null;
    }

    return dotenv.maybeGet(key)?.trim();
  }

  static String get clientId =>
      _readValue('FITBIT_CLIENT_ID')?.isNotEmpty == true
          ? _readValue('FITBIT_CLIENT_ID')!
          : '';

  static String get clientSecret =>
      _readValue('FITBIT_CLIENT_SECRET')?.isNotEmpty == true
          ? _readValue('FITBIT_CLIENT_SECRET')!
          : '';

  static String get redirectUri =>
      _readValue('FITBIT_REDIRECT_URI')?.isNotEmpty == true
          ? _readValue('FITBIT_REDIRECT_URI')!
          : ApiEndpoints.fitbitCallback;

  static String get scope => _readValue('FITBIT_SCOPE')?.isNotEmpty == true
      ? _readValue('FITBIT_SCOPE')!
      : 'activity sleep heartrate profile';

  static int get syncIntervalSeconds {
    final raw = _readValue('FITBIT_SYNC_INTERVAL_SECONDS');
    final parsed = int.tryParse(raw ?? '');
    return parsed != null && parsed >= 60 ? parsed : 300;
  }

  static bool get isConfigured =>
      clientId.trim().isNotEmpty &&
      clientSecret.trim().isNotEmpty &&
      redirectUri.trim().isNotEmpty;

  static Uri authorizationUrl({required String state}) {
    return ApiEndpoints.fitbitAuthorizationUrl(
      clientId: clientId,
      redirectUri: redirectUri,
      scope: scope,
      state: state,
    );
  }
}
