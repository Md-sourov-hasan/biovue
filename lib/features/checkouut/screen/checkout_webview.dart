import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:biovue/features/checkouut/controller/checkout_webview_controller.dart';

class CheckoutWebView extends StatelessWidget {
  final String url;

  const CheckoutWebView({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    final CheckoutWebViewController controller =
        Get.put(CheckoutWebViewController(url: url));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) {
          return;
        }
        await controller.handleBackAction();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: Colors.white,
        body: SafeArea(
          child: const ColoredBox(
            color: Colors.white,
            child: SizedBox.expand(
              child: _CheckoutWebViewBody(),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckoutWebViewBody extends GetView<CheckoutWebViewController> {
  const _CheckoutWebViewBody();

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(controller: controller.webView);
  }
}
