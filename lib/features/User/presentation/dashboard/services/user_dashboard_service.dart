import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:biovue/core/services/storage_service.dart';
import 'package:biovue/core/utils/logging/logger.dart';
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
      AppLoggerHelper.debug('banner: response $responseBody');
      print('fetchBannerImages Status Code: ${response.statusCode}');

      if (response.statusCode != 200) {
        print('fetchBannerImages Error: ${response.reasonPhrase}');
        print('fetchBannerImages Response Body: $responseBody');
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
      print('fetchBannerImages Exception: $e');
      print('fetchBannerImages StackTrace: $stackTrace');
      return const <PremiumOfferBannerModel>[];
    }
  }

  static Future<UserOverviewModel?> fetchOverview() async {
    try {
      final String? token = StorageService.token;
      if (token == null || token.isEmpty) {
        print("fetchOverview: Token is null or empty");
        return null;
      }

      final String tokenType = (StorageService.tokenType ?? 'Bearer').trim();

      var headers = {
        'Accept': 'application/json',
        'Authorization': '$tokenType $token'
      };

      var request = http.Request(
        'GET',
        Uri.parse(ApiEndpoints.userDashboardOverview),
      );

      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();

      var responseBody = await response.stream.bytesToString();
      print('fetchOverview Status Code: ${response.statusCode}');
      print('fetchOverview Response length: ${responseBody.length}');

      if (response.statusCode == 200) {
        try {
          var jsonData = json.decode(responseBody);
          return UserOverviewModel.fromJson(jsonData);
        } catch (parseError, parseTrace) {
          print('fetchOverview Parse Error: $parseError');
          print('fetchOverview Parse StackTrace: $parseTrace');
          return null;
        }
      } else {
        print('fetchOverview Error: ${response.reasonPhrase}');
        print('fetchOverview Response Body: $responseBody');
        return null;
      }
    } catch (e, stackTrace) {
      print('fetchOverview Exception: $e');
      print('fetchOverview StackTrace: $stackTrace');
      return null;
    }
  }

  static Future<UserOverviewChartModel?> fetchOverviewChart(
      {int days = 30}) async {
    try {
      final String? token = StorageService.token;
      if (token == null || token.isEmpty) {
        print("fetchOverviewChart: Token is null or empty");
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
      print('fetchOverviewChart Status Code: ${response.statusCode}');
      print('fetchOverviewChart Response length: ${responseBody.length}');

      if (response.statusCode == 200) {
        try {
          var jsonData = json.decode(responseBody);
          return UserOverviewChartModel.fromJson(jsonData);
        } catch (parseError, parseTrace) {
          print('fetchOverviewChart Parse Error: $parseError');
          print('fetchOverviewChart Parse StackTrace: $parseTrace');
          return null;
        }
      } else {
        print('fetchOverviewChart Error: ${response.reasonPhrase}');
        print('fetchOverviewChart Response Body: $responseBody');
        return null;
      }
    } catch (e, stackTrace) {
      print('fetchOverviewChart Exception: $e');
      print('fetchOverviewChart StackTrace: $stackTrace');
      return null;
    }
  }
}
