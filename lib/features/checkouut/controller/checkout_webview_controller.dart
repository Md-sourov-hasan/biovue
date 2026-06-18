import 'package:biovue/core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

enum CheckoutResult { success, cancel }

class CheckoutWebViewController extends GetxController {
  CheckoutWebViewController({required this.url});

  static const MethodChannel _windowChannel = MethodChannel('biovue/window');
  final String url;
  final RxInt loadingProgress = 0.obs;
  late final WebViewController webView;
  bool _hasResolvedCheckout = false;

  @override
  void onInit() {
    super.onInit();
    _enterCheckoutInputMode();
    final PlatformWebViewControllerCreationParams params =
        const PlatformWebViewControllerCreationParams();

    webView = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (pageUrl) {
            loadingProgress.value = 0;
            _handleCheckoutUrl(pageUrl);
          },
          onProgress: (progress) => loadingProgress.value = progress,
          onPageFinished: (pageUrl) async {
            loadingProgress.value = 100;
            _handleCheckoutUrl(pageUrl);
            await _injectMobileViewportHelpers();
          },
          onNavigationRequest: (request) {
            final String requestUrl = request.url.toLowerCase();
            final CheckoutResult? result = _resolveCheckoutResult(requestUrl);
            if (result != null) {
              _completeCheckout(result);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(url));

    if (webView.platform is AndroidWebViewController) {
      if (kDebugMode) {
        AndroidWebViewController.enableDebugging(true);
      }
      final AndroidWebViewController androidController =
          webView.platform as AndroidWebViewController;
      androidController.setMediaPlaybackRequiresUserGesture(false);
    }
  }

  @override
  void onClose() {
    _restoreDefaultInputMode();
    super.onClose();
  }

  CheckoutResult? _resolveCheckoutResult(String url) {
    final Uri? uri = Uri.tryParse(url);
    final String path = uri?.path.toLowerCase() ?? '';
    final String fragment = uri?.fragment.toLowerCase() ?? '';
    final Map<String, String> query = uri?.queryParameters.map(
          (key, value) => MapEntry(key.toLowerCase(), value.toLowerCase()),
        ) ??
        const <String, String>{};

    final bool isCancelled = _containsPathToken(path, const <String>[
          'cancel',
          'cancelled',
          'canceled',
        ]) ||
        fragment == 'cancel' ||
        fragment == 'cancelled' ||
        fragment == 'canceled' ||
        query['cancel'] == 'true' ||
        query['canceled'] == 'true' ||
        query['cancelled'] == 'true' ||
        query['status'] == 'cancel' ||
        query['status'] == 'cancelled' ||
        query['status'] == 'canceled' ||
        query['redirect_status'] == 'failed';

    if (isCancelled) {
      return CheckoutResult.cancel;
    }

    final bool isSuccessful = _containsPathToken(path, const <String>[
          'success',
          'completed',
          'succeeded',
        ]) ||
        fragment == 'success' ||
        fragment == 'completed' ||
        fragment == 'succeeded' ||
        query['success'] == 'true' ||
        query['status'] == 'success' ||
        query['status'] == 'completed' ||
        query['status'] == 'paid' ||
        query['payment_status'] == 'paid' ||
        query['redirect_status'] == 'succeeded' ||
        query.containsKey('session_id') ||
        query.containsKey('checkout_session_id');

    if (isSuccessful) {
      return CheckoutResult.success;
    }
    return null;
  }

  void _handleCheckoutUrl(String rawUrl) {
    AppLoggerHelper.debug('[CheckoutWebView] URL: $rawUrl');
    final CheckoutResult? result =
        _resolveCheckoutResult(rawUrl.trim().toLowerCase());
    if (result == null) {
      return;
    }
    _completeCheckout(result);
  }

  void _completeCheckout(CheckoutResult result) {
    if (_hasResolvedCheckout) {
      return;
    }
    _hasResolvedCheckout = true;
    Get.back(result: result);
  }

  Future<void> handleBackAction() async {
    if (await webView.canGoBack()) {
      await webView.goBack();
      return;
    }
    _completeCheckout(CheckoutResult.cancel);
  }

  Future<void> reloadPage() async {
    loadingProgress.value = 0;
    await webView.reload();
  }

  Future<void> _injectMobileViewportHelpers() async {
    try {
      await webView.runJavaScript('''
(() => {
  if (window.__biovueCheckoutPatched) {
    return;
  }
  window.__biovueCheckoutPatched = true;

  const ensureViewport = () => {
    let meta = document.querySelector('meta[name="viewport"]');
    if (!meta) {
      meta = document.createElement('meta');
      meta.name = 'viewport';
      document.head.appendChild(meta);
    }
    meta.content =
      'width=device-width, initial-scale=1, maximum-scale=1, viewport-fit=cover';
  };

  const updateInsets = () => {
    const vv = window.visualViewport;
    const keyboardInset = vv
      ? Math.max(0, window.innerHeight - vv.height - vv.offsetTop)
      : 0;

    document.documentElement.style.minHeight = '100%';
    document.body.style.minHeight = '100dvh';
    document.body.style.boxSizing = 'border-box';
    document.body.style.paddingBottom = `\${keyboardInset + 24}px`;
  };

  const scrollIntoView = (target) => {
    if (!target || typeof target.scrollIntoView !== 'function') {
      return;
    }

    window.setTimeout(() => {
      try {
        target.scrollIntoView({
          block: 'center',
          inline: 'nearest',
        });
      } catch (_) {}
      updateInsets();
    }, 180);
  };

  ensureViewport();
  updateInsets();

  if (window.visualViewport) {
    window.visualViewport.addEventListener('resize', updateInsets);
    window.visualViewport.addEventListener('scroll', updateInsets);
  }

  document.addEventListener(
    'focusin',
    (event) => {
      scrollIntoView(event.target);
    },
    true,
  );
})();
''');
    } catch (_) {}
  }

  Future<void> _enterCheckoutInputMode() async {
    try {
      await _windowChannel.invokeMethod<void>('enterCheckoutInputMode');
    } catch (_) {}
  }

  Future<void> _restoreDefaultInputMode() async {
    try {
      await _windowChannel.invokeMethod<void>('restoreDefaultInputMode');
    } catch (_) {}
  }

  bool _containsPathToken(String path, List<String> tokens) {
    if (path.isEmpty) {
      return false;
    }

    final List<String> segments = path
        .split('/')
        .map((segment) => segment.trim().toLowerCase())
        .where((segment) => segment.isNotEmpty)
        .toList(growable: false);

    for (final String token in tokens) {
      if (segments.contains(token)) {
        return true;
      }
    }
    return false;
  }
}
