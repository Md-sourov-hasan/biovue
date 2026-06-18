import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class FitbitAuthorizationScreen extends StatefulWidget {
  const FitbitAuthorizationScreen({
    super.key,
    required this.authorizationUrl,
    required this.redirectUri,
  });

  final Uri authorizationUrl;
  final Uri redirectUri;

  @override
  State<FitbitAuthorizationScreen> createState() =>
      _FitbitAuthorizationScreenState();
}

class _FitbitAuthorizationScreenState extends State<FitbitAuthorizationScreen> {
  late final WebViewController _webViewController;
  bool _isLoading = true;
  bool _hasCompleted = false;

  @override
  void initState() {
    super.initState();
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            _handleUrl(url);
            if (mounted) {
              setState(() => _isLoading = true);
            }
          },
          onPageFinished: (_) {
            if (mounted) {
              setState(() => _isLoading = false);
            }
          },
          onNavigationRequest: (request) {
            if (_handleUrl(request.url)) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(widget.authorizationUrl);
  }

  bool _handleUrl(String url) {
    if (_hasCompleted) {
      return true;
    }

    final uri = Uri.tryParse(url);
    if (uri == null || !_matchesRedirect(uri)) {
      return false;
    }

    _hasCompleted = true;
    Navigator.of(context).pop(uri);
    return true;
  }

  bool _matchesRedirect(Uri uri) {
    final redirect = widget.redirectUri;
    final sameScheme = uri.scheme == redirect.scheme;
    final sameHost = uri.host == redirect.host;
    final samePath = redirect.path.isEmpty || uri.path == redirect.path;
    return sameScheme && sameHost && samePath;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connect Fitbit'),
        actions: [
          IconButton(
            tooltip: 'Close',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _webViewController),
          if (_isLoading)
            const LinearProgressIndicator(
              minHeight: 2,
              color: Color(0xFF15A7A5),
            ),
        ],
      ),
    );
  }
}
