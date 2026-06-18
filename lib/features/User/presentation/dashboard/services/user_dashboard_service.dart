import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/features/User/presentation/dashboard/models/premium_offer_banner_model.dart';
import 'package:biovue/features/User/presentation/dashboard/models/user_overview_chart_model.dart';
import 'package:biovue/features/User/presentation/dashboard/models/user_overview_model.dart';

class UserDashboardService {
  static Future<List<PremiumOfferBannerModel>> fetchBanners() async {
    try {
      final String? token = StorageService.token;
      final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();

      final Map<String, String> headers = <String, String>{
        'Accept': 'application/json',
        if (token != null && token.isNotEmpty)
          'Authorization': '$tokenType $token',
      };

      final http.Request request = http.Request(
        'GET',
        Uri.parse(ApiEndpoints.banner),
      );

      request.headers.addAll(headers);

      final http.StreamedResponse response = await request.send();
      final String responseBody = await response.stream.bytesToString();
      
      final String methodColor = '\x1B[96m'; // Cyan
      final String statusColor = response.statusCode == 200 ? '\x1B[92m' : '\x1B[91m'; // Green/Red
      final String bodyColor = '\x1B[93m'; // Yellow
      final String reset = '\x1B[0m';

      debugPrint('$methodColor[API Response] GET ${ApiEndpoints.banner}$reset');
      debugPrint('${statusColor}Status Code: ${response.statusCode}$reset');
      debugPrint('${bodyColor}Response Body: $responseBody$reset');

      if (response.statusCode != 200) {
        return const <PremiumOfferBannerModel>[];
      }

      final dynamic jsonData = json.decode(responseBody);
      final List<dynamic> items = jsonData is Map<String, dynamic>
          ? (jsonData['data'] as List<dynamic>? ?? const <dynamic>[])
          : const <dynamic>[];

      return items
          .whereType<Map<String, dynamic>>()
          .map(PremiumOfferBannerModel.fromJson)
          .where((item) =>
              item.isActive &&
              item.adsType.toLowerCase() == 'banner' &&
              item.imageUrl.isNotEmpty)
          .toList(growable: false);
    } catch (e, stackTrace) {
      debugPrint('==================================================');
      debugPrint('[API GET Exception] fetchBanners');
      debugPrint('URL: ${ApiEndpoints.banner}');
      debugPrint('Exception: $e');
      debugPrint('StackTrace: $stackTrace');
      debugPrint('==================================================');
      return const <PremiumOfferBannerModel>[];
    }
  }

  static Future<UserOverviewModel?> fetchOverview() async {
    try {
      final String? token = StorageService.token;
      if (token == null || token.isEmpty) {
        debugPrint("fetchOverview: Token is null or empty");
        return null;
      }

      final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();

      var headers = {
        'Accept': 'application/json',
        'Authorization': '$tokenType $token'
      };

      var request = http.Request(
        'GET',
        Uri.parse(ApiEndpoints.healthReport),
      );

      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();

      var responseBody = await response.stream.bytesToString();
      
      final String methodColor = '\x1B[96m'; // Cyan
      final String statusColor = response.statusCode == 200 ? '\x1B[92m' : '\x1B[91m'; // Green/Red
      final String bodyColor = '\x1B[93m'; // Yellow
      final String reset = '\x1B[0m';

      debugPrint('$methodColor[API Response] GET ${ApiEndpoints.healthReport}$reset');
      debugPrint('${statusColor}Status Code: ${response.statusCode}$reset');
      debugPrint('${bodyColor}Response Body: $responseBody$reset');

      if (response.statusCode == 200) {
        try {
          var jsonData = json.decode(responseBody);
          return UserOverviewModel.fromJson(jsonData);
        } catch (parseError, parseTrace) {
          debugPrint('[API Parser Error] fetchOverview: $parseError');
          debugPrint('StackTrace: $parseTrace');
          return null;
        }
      } else {
        return null;
      }
    } catch (e, stackTrace) {
      debugPrint('==================================================');
      debugPrint('[API GET Exception] fetchOverview');
      debugPrint('URL: ${ApiEndpoints.healthReport}');
      debugPrint('Exception: $e');
      debugPrint('StackTrace: $stackTrace');
      debugPrint('==================================================');
      return null;
    }
  }

  static Future<UserOverviewChartModel?> fetchOverviewChart(
      {int days = 30}) async {
    try {
      final String? token = StorageService.token;
      if (token == null || token.isEmpty) {
        debugPrint("fetchOverviewChart: Token is null or empty");
        return null;
      }

      final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();

      var headers = {
        'Accept': 'application/json',
        'Authorization': '$tokenType $token'
      };

      var request = http.Request(
        'GET',
        Uri.parse('${ApiEndpoints.userDashboardChart}?days=$days'),
      );

      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();

      var responseBody = await response.stream.bytesToString();
      
      final String methodColor = '\x1B[96m'; // Cyan
      final String statusColor = response.statusCode == 200 ? '\x1B[92m' : '\x1B[91m'; // Green/Red
      final String bodyColor = '\x1B[93m'; // Yellow
      final String reset = '\x1B[0m';

      debugPrint('$methodColor[API Response] GET ${ApiEndpoints.userDashboardChart}?days=$days$reset');
      debugPrint('${statusColor}Status Code: ${response.statusCode}$reset');
      debugPrint('${bodyColor}Response Body: $responseBody$reset');

      if (response.statusCode == 200) {
        try {
          var jsonData = json.decode(responseBody);
          return UserOverviewChartModel.fromJson(jsonData);
        } catch (parseError, parseTrace) {
          debugPrint('[API Parser Error] fetchOverviewChart: $parseError');
          debugPrint('StackTrace: $parseTrace');
          return null;
        }
      } else {
        return null;
      }
    } catch (e, stackTrace) {
      debugPrint('==================================================');
      debugPrint('[API GET Exception] fetchOverviewChart');
      debugPrint('URL: ${ApiEndpoints.userDashboardChart}?days=$days');
      debugPrint('Exception: $e');
      debugPrint('StackTrace: $stackTrace');
      debugPrint('==================================================');
      return null;
    }
  }
}
