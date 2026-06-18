import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'app.dart';
import 'core/common/controllers/measurement_system_controller.dart';
import 'core/services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (defaultTargetPlatform == TargetPlatform.android) {
    WebViewPlatform.instance = AndroidWebViewPlatform();
  } else if (defaultTargetPlatform == TargetPlatform.iOS) {
    WebViewPlatform.instance = WebKitWebViewPlatform();
  }

  try {
    // Keep Fitbit config in `.env` so future credentials stay out of git.
    await dotenv.load(fileName: '.env');
  } catch (_) {
    debugPrint(
      '[Biovue] .env not found. Fitbit will continue with safe fallback values.',
    );
  }

  await StorageService.init();
  MeasurementSystemController.ensureRegistered();

  runApp(const MyApp());
}
