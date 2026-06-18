import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:flutter/material.dart';

class DashboardStatModel {
  const DashboardStatModel({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBackgroundColor,
  });

  final String title;
  final int value;
  final IconData icon;
  final Color iconColor;
  final Color iconBackgroundColor;
}

class DashboardProductModel {
  const DashboardProductModel({
    required this.id,
    required this.name,
    required this.shopUrl,
    required this.status,
    required this.price,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final String shopUrl;
  final String status;
  final String price;
  final String? imageUrl;

  factory DashboardProductModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? nestedData =
        _asStringKeyedMap(json['product']) ??
        _asStringKeyedMap(json['item']) ??
        _asStringKeyedMap(json['data']);
    final Map<String, dynamic> source = nestedData ?? json;

    return DashboardProductModel(
      id: _pickFirstString(source, <String>['id', 'product_id', 'uuid']),
      name: _pickFirstString(
        source,
        <String>['product_name', 'name', 'title'],
      ),
      shopUrl: _pickFirstString(
        source,
        <String>['redirect_url', 'url', 'link'],
      ),
      status: _normalizeStatusLabel(
        _pickFirstString(
          source,
          <String>['status', 'product_status', 'state'],
        ),
      ),
      price: _pickFirstPriceString(
        source,
        <String>['price', 'amount', 'sale_price'],
      ),
      imageUrl: _resolveImageUrl(source),
    );
  }
}

class DashboardDataWrapper {
  const DashboardDataWrapper({
    required this.totalProducts,
    required this.activeProducts,
    required this.draftProducts,
    required this.recentProducts,
  });

  final int totalProducts;
  final int activeProducts;
  final int draftProducts;
  final List<DashboardProductModel> recentProducts;

  factory DashboardDataWrapper.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> source =
        _asStringKeyedMap(json['data']) ?? json;
    final Map<String, dynamic> statsJson =
        _asStringKeyedMap(source['stats']) ??
        _asStringKeyedMap(json['stats']) ??
        source;

    final List<dynamic> productsJson = _pickFirstList(
      source,
      <String>['recent_products', 'products', 'items', 'data'],
    );

    return DashboardDataWrapper(
      totalProducts: _pickFirstInt(
        statsJson,
        <String>['total_products', 'products_count', 'total'],
      ),
      activeProducts: _pickFirstInt(
        statsJson,
        <String>['active_products', 'published_products', 'active'],
      ),
      draftProducts: _pickFirstInt(
        statsJson,
        <String>['draft_products', 'inactive_products', 'draft'],
      ),
      recentProducts: productsJson
          .map(_asStringKeyedMap)
          .whereType<Map<String, dynamic>>()
          .map(DashboardProductModel.fromJson)
          .toList(growable: false),
    );
  }
}

Map<String, dynamic>? _asStringKeyedMap(dynamic value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return value.map(
      (dynamic key, dynamic mapValue) => MapEntry(key.toString(), mapValue),
    );
  }
  return null;
}

List<dynamic> _pickFirstList(Map<String, dynamic> json, List<String> keys) {
  for (final String key in keys) {
    final dynamic value = json[key];
    if (value is List) {
      return value;
    }
  }
  return const <dynamic>[];
}

String _pickFirstString(Map<String, dynamic> json, List<String> keys) {
  for (final String key in keys) {
    final dynamic value = json[key];
    if (value == null) {
      continue;
    }

    final String text = value.toString().trim();
    if (text.isNotEmpty && text.toLowerCase() != 'null') {
      return text;
    }
  }

  return '';
}

int _pickFirstInt(Map<String, dynamic> json, List<String> keys) {
  for (final String key in keys) {
    final dynamic value = json[key];
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      final int? parsed = int.tryParse(value.trim());
      if (parsed != null) {
        return parsed;
      }
    }
  }
  return 0;
}

String _pickFirstPriceString(Map<String, dynamic> json, List<String> keys) {
  for (final String key in keys) {
    final dynamic value = json[key];
    if (value == null) {
      continue;
    }

    if (value is num) {
      if (value == value.toInt()) {
        return '\$${value.toStringAsFixed(0)}';
      }
      return '\$${value.toStringAsFixed(2)}';
    }

    if (value is String) {
      final String trimmed = value.trim();
      if (trimmed.isEmpty) {
        continue;
      }
      return trimmed.startsWith('\$') ? trimmed : '\$$trimmed';
    }
  }

  return '\$0';
}

String _normalizeStatusLabel(String value) {
  final String normalized = value.trim().toLowerCase();
  if (normalized == 'draft' || normalized == 'inactive') {
    return 'Draft';
  }
  return 'Active';
}

String? _resolveImageUrl(Map<String, dynamic> source) {
  final Map<String, dynamic>? imageMap =
      _asStringKeyedMap(source['image']) ??
      _asStringKeyedMap(source['product_image']);

  final String raw = imageMap != null
      ? _pickFirstString(
          imageMap,
          <String>['url', 'image_url', 'image', 'path', 'thumbnail'],
        )
      : _pickFirstString(
          source,
          <String>['product_image', 'image_url', 'image', 'thumbnail'],
        );

  if (raw.isEmpty) {
    return null;
  }

  final Uri? parsed = Uri.tryParse(raw);
  if (parsed != null && parsed.hasScheme) {
    return raw;
  }

  final Uri baseUri = Uri.parse(ApiEndpoints.baseUrl);
  final String path = raw.startsWith('/')
      ? raw
      : raw.startsWith('storage/')
          ? '/$raw'
          : '/storage/$raw';

  return baseUri.replace(path: path, query: null, fragment: null).toString();
}
