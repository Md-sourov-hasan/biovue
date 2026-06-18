import 'package:flutter_dotenv/flutter_dotenv.dart';

class MessagingRealtimeConfig {
  const MessagingRealtimeConfig._();

  static String? _readValue(List<String> keys) {
    if (!dotenv.isInitialized) {
      return null;
    }

    for (final String key in keys) {
      final String? value = dotenv.maybeGet(key)?.trim();
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }
    return null;
  }

  static String get appKey =>
      _readValue(const <String>[
        'REVERB_APP_KEY',
        'PUSHER_APP_KEY',
        'VITE_REVERB_APP_KEY',
        'NEXT_PUBLIC_REVERB_APP_KEY',
      ]) ??
      '';

  static String get host =>
      _readValue(const <String>[
        'REVERB_HOST',
        'PUSHER_HOST',
        'VITE_REVERB_HOST',
        'NEXT_PUBLIC_REVERB_HOST',
      ]) ??
      'api.biovuedigitalwellness.com';

  static int get port {
    final String rawPort =
        _readValue(const <String>['REVERB_PORT', 'PUSHER_PORT']) ?? '443';
    return int.tryParse(rawPort) ?? 443;
  }

  static bool get useTls {
    final String rawScheme =
        (_readValue(const <String>['REVERB_SCHEME', 'PUSHER_SCHEME']) ??
                'https')
            .toLowerCase();
    return rawScheme == 'https' || rawScheme == 'wss' || rawScheme == 'tls';
  }

  static String get authEndpoint =>
      _readValue(const <String>['REVERB_AUTH_ENDPOINT']) ??
      'https://api.biovuedigitalwellness.com/api/broadcasting/auth';

  static bool get isConfigured => appKey.isNotEmpty;

  static Uri get socketUri => Uri(
        scheme: useTls ? 'wss' : 'ws',
        host: host,
        port: port,
        path: '/app/$appKey',
        queryParameters: const <String, String>{
          'protocol': '7',
          'client': 'flutter-biovue',
          'version': '1.0',
          'flash': 'false',
        },
      );

  static String channelName(int userId) => 'chat.$userId';

  static String privateChannelName(int userId) =>
      'private-${channelName(userId)}';
}
