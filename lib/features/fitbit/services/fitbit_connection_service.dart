import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/features/User/presentation/dashboard/widgets/user_dashboard_data.dart';
import 'package:biovue/features/fitbit/config/fitbit_env.dart';
import 'package:biovue/features/fitbit/models/fitbit_dashboard_sync_result.dart';
import 'package:biovue/features/fitbit/presentation/fitbit_authorization_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FitbitConnectionService {
  static const String _sessionStorageKey = 'fitbit_oauth_session';

  final NumberFormat _numberFormat = NumberFormat.decimalPattern();
  Timer? _autoSyncTimer;
  _FitbitOAuthSession? _session;
  Future<FitbitDashboardSyncResult?>? _activeSync;
  String? _activeState;

  Future<FitbitDashboardSyncResult> connectAndLoadData() async {
    _ensureConfigured();

    final Uri callbackUri = await _requestAuthorizationCode();
    final String? error = callbackUri.queryParameters['error'];
    if (error != null && error.isNotEmpty) {
      throw StateError('Fitbit authorization failed: $error');
    }

    final String? code = callbackUri.queryParameters['code'];
    if (code == null || code.isEmpty) {
      throw StateError(
          'Fitbit callback did not include an authorization code.');
    }

    final String? state = callbackUri.queryParameters['state'];
    if (_activeState != null && state != _activeState) {
      throw StateError('Fitbit authorization state did not match.');
    }

    _session = await _exchangeAuthorizationCode(code);
    await _saveSession(_session!);

    final result = await refreshConnectedData();
    if (result == null) {
      throw StateError('Fitbit connected, but no live data could be loaded.');
    }
    return result;
  }

  Future<FitbitDashboardSyncResult?> restoreAndLoadData() async {
    _session ??= await _readSession();
    if (_session == null) {
      return null;
    }
    return refreshConnectedData();
  }

  Future<FitbitDashboardSyncResult?> refreshConnectedData() {
    if (_activeSync != null) {
      return _activeSync!;
    }

    _activeSync = _refreshConnectedData().whenComplete(() {
      _activeSync = null;
    });
    return _activeSync!;
  }

  void startAutoSync({
    required ValueChanged<FitbitDashboardSyncResult> onData,
    ValueChanged<Object>? onError,
  }) {
    _autoSyncTimer?.cancel();
    _autoSyncTimer = Timer.periodic(
      Duration(seconds: FitbitEnv.syncIntervalSeconds),
      (_) {
        unawaited(
          refreshConnectedData().then((result) {
            if (result != null) {
              onData(result);
            }
          }).catchError((Object error) {
            onError?.call(error);
          }),
        );
      },
    );
  }

  Future<void> disconnect() async {
    _autoSyncTimer?.cancel();
    _autoSyncTimer = null;

    final session = _session ?? await _readSession();
    if (session != null) {
      unawaited(_revokeAccessToken(session.accessToken));
    }

    _session = null;
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_sessionStorageKey);
  }

  Future<FitbitDashboardSyncResult?> _refreshConnectedData() async {
    _session ??= await _readSession();
    if (_session == null) {
      return null;
    }

    await _refreshTokenIfNeeded();

    final results = await Future.wait<dynamic>([
      _getFitbitJson(_activityPath('steps')),
      _getFitbitJson(_sleepPath()),
      _getFitbitJson(_heartPath()),
      _getFitbitJson(_devicesPath()),
    ]);

    return _buildDashboardResult(
      stepsResponse: results[0],
      sleepResponse: results[1],
      heartResponse: results[2],
      devicesResponse: results[3],
    );
  }

  Future<Uri> _requestAuthorizationCode() async {
    final redirectUri = Uri.parse(FitbitEnv.redirectUri);
    _activeState = _createState();

    final Uri? callbackUri = await Get.to<Uri?>(
      () => FitbitAuthorizationScreen(
        authorizationUrl: FitbitEnv.authorizationUrl(state: _activeState!),
        redirectUri: redirectUri,
      ),
    );

    if (callbackUri == null) {
      throw StateError('Fitbit authorization was cancelled.');
    }
    return callbackUri;
  }

  Future<_FitbitOAuthSession> _exchangeAuthorizationCode(String code) async {
    final response = await http.post(
      Uri.parse(ApiEndpoints.fitbitToken),
      headers: _oauthHeaders,
      body: {
        'client_id': FitbitEnv.clientId,
        'grant_type': 'authorization_code',
        'code': code,
        'redirect_uri': FitbitEnv.redirectUri,
      },
    ).timeout(const Duration(seconds: 30));

    final body = _decodeJsonObject(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(_fitbitErrorMessage(body, response.statusCode));
    }

    return _FitbitOAuthSession.fromTokenResponse(body);
  }

  Future<void> _refreshTokenIfNeeded({bool force = false}) async {
    final session = _session;
    if (session == null) {
      return;
    }

    final bool expiresSoon = DateTime.now()
        .add(const Duration(minutes: 2))
        .isAfter(session.expiresAt);
    if (!force && !expiresSoon) {
      return;
    }

    final response = await http.post(
      Uri.parse(ApiEndpoints.fitbitToken),
      headers: _oauthHeaders,
      body: {
        'client_id': FitbitEnv.clientId,
        'grant_type': 'refresh_token',
        'refresh_token': session.refreshToken,
      },
    ).timeout(const Duration(seconds: 30));

    final body = _decodeJsonObject(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(_fitbitErrorMessage(body, response.statusCode));
    }

    _session = session.copyWithTokenResponse(body);
    await _saveSession(_session!);
  }

  Future<dynamic> _getFitbitJson(String path, {bool canRetry = true}) async {
    final session = _session;
    if (session == null) {
      throw StateError('Fitbit is not connected.');
    }

    final response = await http.get(
      Uri.parse(path),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer ${session.accessToken}',
      },
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode == 401 && canRetry) {
      await _refreshTokenIfNeeded(force: true);
      return _getFitbitJson(path, canRetry: false);
    }

    final decoded = jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final body = decoded is Map<String, dynamic> ? decoded : null;
      throw StateError(_fitbitErrorMessage(body, response.statusCode));
    }
    return decoded;
  }

  FitbitDashboardSyncResult _buildDashboardResult({
    required dynamic stepsResponse,
    required dynamic sleepResponse,
    required dynamic heartResponse,
    required dynamic devicesResponse,
  }) {
    final int? steps = _readSteps(stepsResponse);
    final int? sleepMinutes = _readSleepMinutes(sleepResponse);
    final int? restingHeartRate = _readRestingHeartRate(heartResponse);
    final _FitbitDeviceSummary device = _readDeviceSummary(devicesResponse);

    return FitbitDashboardSyncResult(
      deviceName: device.name,
      syncedAtLabel: _syncedAtLabel(device.lastSyncTime),
      steps: steps,
      sleepHours: sleepMinutes == null ? null : sleepMinutes / 60,
      restingHeartRate: restingHeartRate,
      healthItems: [
        DashboardHealthItem(
          title: 'Fitbit Daily Steps',
          value: steps == null ? '--' : _numberFormat.format(steps),
          status: 'Latest step count from Fitbit today',
          plan: 'Refreshes automatically from your connected Fitbit account',
          note: steps == null
              ? 'Fitbit has not returned today\'s step total yet.'
              : 'Pulled directly from Fitbit activity data.',
          valueColor: const Color(0xFF22B455),
        ),
        DashboardHealthItem(
          title: 'Fitbit Sleep Hours',
          value: sleepMinutes == null
              ? '--'
              : '${(sleepMinutes / 60).toStringAsFixed(1)} hrs',
          status: 'Latest sleep summary from Fitbit',
          plan: 'Includes Fitbit sleep records for today',
          note: sleepMinutes == null
              ? 'No Fitbit sleep summary is available for today yet.'
              : 'Calculated from Fitbit total minutes asleep.',
          valueColor: const Color(0xFF2468F5),
        ),
        DashboardHealthItem(
          title: 'Resting Heart Rate',
          value: restingHeartRate == null ? '--' : '$restingHeartRate bpm',
          status: 'Latest resting heart rate reported by Fitbit',
          plan: 'Updates when Fitbit publishes a new resting rate',
          note: restingHeartRate == null
              ? 'Fitbit has not reported resting heart rate for today yet.'
              : 'Pulled directly from Fitbit heart data.',
          valueColor: const Color(0xFFC95C1A),
        ),
      ],
    );
  }

  int? _readSteps(dynamic response) {
    final map = _asMap(response);
    final rows = map?['activities-steps'];
    if (rows is! List || rows.isEmpty) {
      return null;
    }
    final first = _asMap(rows.first);
    return _toInt(first?['value']);
  }

  int? _readSleepMinutes(dynamic response) {
    final summary = _asMap(_asMap(response)?['summary']);
    final summaryMinutes = _toInt(summary?['totalMinutesAsleep']);
    if (summaryMinutes != null) {
      return summaryMinutes;
    }

    final sleep = _asMap(response)?['sleep'];
    if (sleep is! List || sleep.isEmpty) {
      return null;
    }

    var total = 0;
    for (final entry in sleep) {
      total += _toInt(_asMap(entry)?['minutesAsleep']) ?? 0;
    }
    return total > 0 ? total : null;
  }

  int? _readRestingHeartRate(dynamic response) {
    final rows = _asMap(response)?['activities-heart'];
    if (rows is! List || rows.isEmpty) {
      return null;
    }
    final value = _asMap(_asMap(rows.first)?['value']);
    return _toInt(value?['restingHeartRate']);
  }

  _FitbitDeviceSummary _readDeviceSummary(dynamic response) {
    if (response is! List || response.isEmpty) {
      return const _FitbitDeviceSummary(name: 'Fitbit');
    }

    final device = _asMap(response.first);
    final name = _toString(device?['deviceVersion']);
    final lastSyncTime = DateTime.tryParse(_toString(device?['lastSyncTime']));
    return _FitbitDeviceSummary(
      name: name.isEmpty ? 'Fitbit' : 'Fitbit $name',
      lastSyncTime: lastSyncTime,
    );
  }

  Future<void> _saveSession(_FitbitOAuthSession session) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_sessionStorageKey, jsonEncode(session));
  }

  Future<_FitbitOAuthSession?> _readSession() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_sessionStorageKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return _FitbitOAuthSession.fromJson(decoded);
      }
    } catch (_) {
      await preferences.remove(_sessionStorageKey);
    }
    return null;
  }

  Future<void> _revokeAccessToken(String accessToken) async {
    try {
      await http.post(
        Uri.parse(ApiEndpoints.fitbitRevoke),
        headers: _oauthHeaders,
        body: {'token': accessToken},
      ).timeout(const Duration(seconds: 15));
    } catch (_) {
      // Local disconnect should still succeed if Fitbit's revoke endpoint is
      // temporarily unavailable.
    }
  }

  Map<String, String> get _oauthHeaders {
    final basicAuth = base64Encode(
      utf8.encode('${FitbitEnv.clientId}:${FitbitEnv.clientSecret}'),
    );
    return {
      'Accept': 'application/json',
      'Authorization': 'Basic $basicAuth',
      'Content-Type': 'application/x-www-form-urlencoded',
    };
  }

  String _activityPath(String resource) =>
      ApiEndpoints.fitbitActivityTimeseries(
        userId: _session!.userId,
        resource: resource,
      );

  String _sleepPath() => ApiEndpoints.fitbitSleep(userId: _session!.userId);

  String _heartPath() => ApiEndpoints.fitbitHeartRate(userId: _session!.userId);

  String _devicesPath() => ApiEndpoints.fitbitDevices(_session!.userId);

  void _ensureConfigured() {
    if (!FitbitEnv.isConfigured) {
      throw StateError(
        'Fitbit OAuth is missing FITBIT_CLIENT_ID, FITBIT_CLIENT_SECRET, or FITBIT_REDIRECT_URI.',
      );
    }
  }

  String _createState() {
    final random = Random.secure();
    final bytes = List<int>.generate(24, (_) => random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  Map<String, dynamic> _decodeJsonObject(String body) {
    final decoded = jsonDecode(body);
    return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
  }

  String _fitbitErrorMessage(Map<String, dynamic>? body, int statusCode) {
    final errors = body?['errors'];
    if (errors is List && errors.isNotEmpty) {
      final first = _asMap(errors.first);
      final message = _toString(first?['message']);
      if (message.isNotEmpty) {
        return message;
      }
    }

    final message = _toString(body?['message']);
    if (message.isNotEmpty) {
      return message;
    }
    return 'Fitbit request failed with status $statusCode.';
  }

  String _syncedAtLabel(DateTime? syncedAt) {
    if (syncedAt == null) {
      return 'synced just now';
    }

    final difference = DateTime.now().difference(syncedAt);
    if (difference.inMinutes < 1) {
      return 'synced just now';
    }
    if (difference.inMinutes < 60) {
      return 'synced ${difference.inMinutes} mins ago';
    }
    if (difference.inHours < 24) {
      return 'synced ${difference.inHours} hrs ago';
    }
    return 'synced ${DateFormat.MMMd().add_jm().format(syncedAt)}';
  }

  Map<String, dynamic>? _asMap(dynamic value) {
    return value is Map<String, dynamic> ? value : null;
  }

  int? _toInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.round();
    }
    return int.tryParse(_toString(value));
  }

  String _toString(dynamic value) => value?.toString().trim() ?? '';

  void dispose() {
    _autoSyncTimer?.cancel();
    _autoSyncTimer = null;
  }
}

class _FitbitOAuthSession {
  const _FitbitOAuthSession({
    required this.userId,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  final String userId;
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  factory _FitbitOAuthSession.fromTokenResponse(
    Map<String, dynamic> json, {
    String fallbackUserId = '-',
    String fallbackRefreshToken = '',
  }) {
    final expiresIn = json['expires_in'] is int
        ? json['expires_in'] as int
        : int.tryParse(json['expires_in']?.toString() ?? '') ?? 28800;
    final accessToken = json['access_token']?.toString() ?? '';
    final refreshToken = json['refresh_token']?.toString() ?? '';

    if (accessToken.isEmpty) {
      throw StateError(
          'Fitbit token response did not include an access token.');
    }
    if (refreshToken.isEmpty && fallbackRefreshToken.isEmpty) {
      throw StateError(
        'Fitbit token response did not include a refresh token.',
      );
    }

    return _FitbitOAuthSession(
      userId: json['user_id']?.toString() ?? fallbackUserId,
      accessToken: accessToken,
      refreshToken: refreshToken.isEmpty ? fallbackRefreshToken : refreshToken,
      expiresAt: DateTime.now().add(Duration(seconds: expiresIn)),
    );
  }

  factory _FitbitOAuthSession.fromJson(Map<String, dynamic> json) {
    return _FitbitOAuthSession(
      userId: json['user_id']?.toString() ?? '-',
      accessToken: json['access_token']?.toString() ?? '',
      refreshToken: json['refresh_token']?.toString() ?? '',
      expiresAt: DateTime.tryParse(json['expires_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  _FitbitOAuthSession copyWithTokenResponse(Map<String, dynamic> json) {
    final next = _FitbitOAuthSession.fromTokenResponse(
      json,
      fallbackUserId: userId,
      fallbackRefreshToken: refreshToken,
    );
    return next;
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'expires_at': expiresAt.toIso8601String(),
    };
  }
}

class _FitbitDeviceSummary {
  const _FitbitDeviceSummary({
    required this.name,
    this.lastSyncTime,
  });

  final String name;
  final DateTime? lastSyncTime;
}
