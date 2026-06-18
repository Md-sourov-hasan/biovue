// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:html' as html;
import 'dart:js' as js;

import 'package:biovue/core/utils/logging/logger.dart';

const String _recaptchaScriptId = 'biovue-recaptcha-v3-script';
const String _recaptchaHelperScriptId = 'biovue-recaptcha-v3-helper';

Completer<void>? _scriptLoadCompleter;

Future<String?> executeRecaptchaToken({
  required String siteKey,
  required String action,
  required bool useEnterprise,
  required bool useRecaptchaNet,
}) async {
  final String trimmedSiteKey = siteKey.trim();
  final String trimmedAction = action.trim();

  if (trimmedSiteKey.isEmpty || trimmedAction.isEmpty) {
    return null;
  }

  await _ensureScriptLoaded(
    siteKey: trimmedSiteKey,
    useEnterprise: useEnterprise,
    useRecaptchaNet: useRecaptchaNet,
  );
  _ensureHelperScript();

  try {
    final Completer<String> completer = Completer<String>();

    js.context.callMethod(
      'biovueRecaptchaExecute',
      <Object?>[
        trimmedSiteKey,
        trimmedAction,
        useEnterprise,
        js.JsFunction.withThis((_, dynamic token) {
          final String resolvedToken = (token ?? '').toString().trim();
          if (!completer.isCompleted) {
            completer.complete(resolvedToken);
          }
        }),
        js.JsFunction.withThis((_, dynamic error) {
          final String message =
              (error ?? 'Unknown reCAPTCHA error').toString();
          if (!completer.isCompleted) {
            completer.completeError(StateError(message));
          }
        }),
      ],
    );

    final String token = await completer.future;
    if (token.isEmpty) {
      throw StateError('reCAPTCHA returned an empty token.');
    }

    return token;
  } catch (error) {
    AppLoggerHelper.error('reCAPTCHA v3 execution failed', error);
    rethrow;
  }
}

Future<void> _ensureScriptLoaded({
  required String siteKey,
  required bool useEnterprise,
  required bool useRecaptchaNet,
}) async {
  if (_scriptLoadCompleter != null) {
    return _scriptLoadCompleter!.future;
  }

  if (_isApiReady(useEnterprise: useEnterprise)) {
    _scriptLoadCompleter = Completer<void>()..complete();
    return _scriptLoadCompleter!.future;
  }

  final Completer<void> completer = Completer<void>();
  _scriptLoadCompleter = completer;

  final html.Element? existingScript =
      html.document.getElementById(_recaptchaScriptId);

  if (existingScript is html.ScriptElement) {
    _waitForApiReady(completer, useEnterprise: useEnterprise);
    return completer.future;
  }

  final html.ScriptElement script = html.ScriptElement()
    ..id = _recaptchaScriptId
    ..type = 'text/javascript'
    ..async = true
    ..defer = true
    ..src =
        'https://${useRecaptchaNet ? 'www.recaptcha.net' : 'www.google.com'}/recaptcha/api.js?render=$siteKey';

  script.onError.first.then((_) {
    if (!completer.isCompleted) {
      completer.completeError(
        StateError('Failed to load the reCAPTCHA v3 script.'),
      );
    }
    _scriptLoadCompleter = null;
  });

  script.onLoad.first.then((_) {
    _waitForApiReady(completer, useEnterprise: useEnterprise);
  });

  (html.document.head ?? html.document.body)?.append(script);
  return completer.future;
}

void _waitForApiReady(
  Completer<void> completer, {
  required bool useEnterprise,
}) {
  _waitUntil(
    () => _isApiReady(useEnterprise: useEnterprise),
  ).then((_) {
    if (!completer.isCompleted) {
      completer.complete();
    }
  }).catchError((Object error, StackTrace stackTrace) {
    AppLoggerHelper.error('Timed out while waiting for reCAPTCHA v3', error);
    if (!completer.isCompleted) {
      completer.completeError(error, stackTrace);
    }
    _scriptLoadCompleter = null;
  });
}

bool _isApiReady({required bool useEnterprise}) {
  if (!js.context.hasProperty('grecaptcha')) {
    return false;
  }

  final Object? root = js.context['grecaptcha'];
  if (root is! js.JsObject) {
    return false;
  }

  final Object? api = useEnterprise ? root['enterprise'] : root;
  if (api is! js.JsObject) {
    return false;
  }

  return api.hasProperty('execute') && api.hasProperty('ready');
}

Future<void> _waitUntil(
  bool Function() test, {
  Duration timeout = const Duration(seconds: 10),
  Duration interval = const Duration(milliseconds: 100),
}) async {
  final Stopwatch stopwatch = Stopwatch()..start();
  while (stopwatch.elapsed < timeout) {
    if (test()) {
      return;
    }
    await Future<void>.delayed(interval);
  }

  throw TimeoutException('Timed out while waiting for reCAPTCHA v3.');
}

void _ensureHelperScript() {
  if (html.document.getElementById(_recaptchaHelperScriptId) != null) {
    return;
  }

  final html.ScriptElement helperScript = html.ScriptElement()
    ..id = _recaptchaHelperScriptId
    ..type = 'text/javascript'
    ..text = '''
window.biovueRecaptchaExecute = window.biovueRecaptchaExecute || function(siteKey, action, useEnterprise, onSuccess, onError) {
  var root = window.grecaptcha;
  if (!root) {
    onError('grecaptcha is not available.');
    return;
  }

  var api = useEnterprise ? root.enterprise : root;
  if (!api) {
    onError('Requested reCAPTCHA API is not available.');
    return;
  }

  try {
    api.ready(function() {
      api.execute(siteKey, { action: action })
        .then(function(token) { onSuccess(token); })
        .catch(function(error) { onError(String(error)); });
    });
  } catch (error) {
    onError(String(error));
  }
};
''';

  (html.document.head ?? html.document.body)?.append(helperScript);
}
