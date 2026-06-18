import 'package:biovue/core/apiendpoind/api_endpoints.dart';

class MyProductItemModel {
  const MyProductItemModel({
    required this.id,
    required this.supplierId,
    required this.name,
    required this.description,
    required this.redirectUrl,
    required this.price,
    required this.status,
    required this.imageUrl,
    this.category = '',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String supplierId;
  final String name;
  final String description;
  final String redirectUrl;
  final String price;
  final String status;
  final String imageUrl;
  final String category;
  final String? createdAt;
  final String? updatedAt;

  factory MyProductItemModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? nestedData =
        _asStringKeyedMap(json['product']) ??
        _asStringKeyedMap(json['item']) ??
        _asStringKeyedMap(json['data']);
    final Map<String, dynamic> source = nestedData ?? json;
    final Map<String, dynamic>? categoryMap =
        _asStringKeyedMap(source['category']);
    final String rawStatus = _pickFirstStatusString(
      source,
      <String>[
        'status',
        'product_status',
        'state',
        'current_status',
        'status_label',
      ],
    );

    return MyProductItemModel(
      id: _pickFirstString(source, <String>['id', 'product_id', 'uuid']),
      supplierId: _pickFirstString(
        source,
        <String>['supplier_id', 'supplierId', 'user_id'],
      ),
      name: _pickFirstString(
        source,
        <String>['name', 'product_name', 'title'],
      ),
      description: _pickFirstString(
        source,
        <String>['description', 'details', 'body'],
      ),
      redirectUrl: _pickFirstString(
        source,
        <String>['redirect_url', 'url', 'link'],
      ),
      price: _pickFirstPriceString(
        source,
        <String>['price', 'amount', 'sale_price'],
      ),
      status: myProductStatusLabelFromApiValue(
        rawStatus,
        isDraftValue: source['is_draft'] ?? source['draft'],
        isPublishedValue: source['is_published'] ?? source['published'],
        isActiveValue: source['is_active'] ?? source['active'],
      ),
      imageUrl: _resolveImageUrl(source),
      category: categoryMap != null
          ? _pickFirstString(
              categoryMap,
              <String>['name', 'category_name', 'category', 'type'],
            )
          : _pickFirstString(
              source,
              <String>['category_name', 'category', 'type'],
            ),
      createdAt: _pickFirstNullableString(source, <String>['created_at']),
      updatedAt: _pickFirstNullableString(source, <String>['updated_at']),
    );
  }

  bool get isDraft {
    final String normalized = status.trim().toLowerCase();
    return normalized == 'draft' || normalized == 'inactive';
  }

  MyProductItemModel copyWith({
    String? id,
    String? supplierId,
    String? name,
    String? description,
    String? redirectUrl,
    String? price,
    String? status,
    String? imageUrl,
    String? category,
    String? createdAt,
    String? updatedAt,
  }) {
    return MyProductItemModel(
      id: id ?? this.id,
      supplierId: supplierId ?? this.supplierId,
      name: name ?? this.name,
      description: description ?? this.description,
      redirectUrl: redirectUrl ?? this.redirectUrl,
      price: price ?? this.price,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toViewArguments() {
    return <String, dynamic>{
      'name': name,
      'url': redirectUrl,
      'price': double.tryParse(price.replaceAll(',', '').trim()) ?? 0.0,
      'imageUrl': imageUrl,
      'description': description,
    };
  }
}

class MyProductListResponseModel {
  const MyProductListResponseModel({
    required this.status,
    required this.message,
    required this.items,
  });

  final bool status;
  final String message;
  final List<MyProductItemModel> items;

  factory MyProductListResponseModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawItems = _pickFirstList(
      json,
      <String>['data', 'products', 'items'],
    );

    return MyProductListResponseModel(
      status: _toBool(json['status'] ?? json['success'] ?? true),
      message: (json['message'] ?? json['detail'] ?? '').toString().trim(),
      items: rawItems
          .map(_asStringKeyedMap)
          .whereType<Map<String, dynamic>>()
          .map(MyProductItemModel.fromJson)
          .where((MyProductItemModel item) => item.id.isNotEmpty)
          .toList(growable: false),
    );
  }
}

class MyProductUpdateRequestModel {
  const MyProductUpdateRequestModel({
    required this.productName,
    required this.category,
    required this.description,
    required this.price,
    required this.redirectUrl,
    required this.isDraft,
  });

  final String productName;
  final String category;
  final String description;
  final String price;
  final String redirectUrl;
  final bool isDraft;

  String get normalizedUrl {
    final String raw = redirectUrl.trim();
    if (raw.isEmpty) {
      return raw;
    }

    final Uri? parsed = Uri.tryParse(raw);
    if (parsed != null && parsed.hasScheme) {
      return raw;
    }

    return 'https://$raw';
  }

  String get normalizedPrice {
    final String sanitized = price.replaceAll(',', '').trim();
    final double? parsed = double.tryParse(sanitized);
    if (parsed == null) {
      return sanitized;
    }

    if (parsed == parsed.truncateToDouble()) {
      return parsed.toStringAsFixed(0);
    }

    return parsed.toStringAsFixed(2);
  }

  Map<String, String> toMultipartFields() {
    final String normalizedLink = normalizedUrl;

    return <String, String>{
      'name': productName.trim(),
      'product_name': productName.trim(),
      'category': category.trim(),
      'description': description.trim(),
      'price': normalizedPrice,
      'url': normalizedLink,
      'redirect_url': normalizedLink,
      'status': isDraft ? 'draft' : 'published',
      'is_draft': isDraft ? '1' : '0',
    };
  }
}

class MyProductUpdateResponseModel {
  const MyProductUpdateResponseModel({
    required this.status,
    required this.message,
    this.product,
  });

  final bool status;
  final String message;
  final MyProductItemModel? product;

  factory MyProductUpdateResponseModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? productMap =
        _asStringKeyedMap(json['data']) ??
        _asStringKeyedMap(json['product']) ??
        _asStringKeyedMap(json['item']);

    return MyProductUpdateResponseModel(
      status: _toBool(json['status'] ?? json['success'] ?? true),
      message: (json['message'] ?? json['detail'] ?? '').toString().trim(),
      product:
          productMap == null ? null : MyProductItemModel.fromJson(productMap),
    );
  }
}

class MyProductStatusUpdateRequestModel {
  const MyProductStatusUpdateRequestModel({
    required this.status,
  });

  final String status;

  Map<String, dynamic> toJson() {
    final String normalized = status.trim().toLowerCase();
    return <String, dynamic>{
      'status':
          normalized == 'active' || normalized == 'published'
              ? 'published'
              : 'draft',
    };
  }
}

class MyProductStatusUpdateResponseModel {
  const MyProductStatusUpdateResponseModel({
    required this.status,
    required this.message,
    this.productId,
    this.currentStatus,
  });

  final bool status;
  final String message;
  final String? productId;
  final String? currentStatus;

  factory MyProductStatusUpdateResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final Map<String, dynamic>? data = _asStringKeyedMap(json['data']);

    return MyProductStatusUpdateResponseModel(
      status: _toBool(json['status'] ?? json['success'] ?? true),
      message: (json['message'] ?? json['detail'] ?? '').toString().trim(),
      productId: _pickFirstNullableString(
        data ?? json,
        <String>['id', 'product_id', 'uuid'],
      ),
      currentStatus: _pickFirstNullableString(
        data ?? json,
        <String>['current_status', 'status'],
      ),
    );
  }
}

class MyProductDeleteResponseModel {
  const MyProductDeleteResponseModel({
    required this.status,
    required this.message,
  });

  final bool status;
  final String message;

  factory MyProductDeleteResponseModel.fromJson(Map<String, dynamic> json) {
    return MyProductDeleteResponseModel(
      status: _toBool(json['status'] ?? json['success'] ?? true),
      message: (json['message'] ?? json['detail'] ?? '').toString().trim(),
    );
  }
}

String myProductStatusLabelFromApiValue(
  String value, {
  dynamic isDraftValue,
  dynamic isPublishedValue,
  dynamic isActiveValue,
}) {
  final String normalized = value.trim().toLowerCase();

  if (_isDraftStatusValue(normalized)) {
    return 'Draft';
  }

  if (_isActiveStatusValue(normalized)) {
    return 'Active';
  }

  if (_toBool(isDraftValue)) {
    return 'Draft';
  }

  if (_toBool(isPublishedValue) || _toBool(isActiveValue)) {
    return 'Active';
  }

  return 'Active';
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
    if (value is Map) {
      final Map<String, dynamic> nestedMap = value.map(
        (dynamic nestedKey, dynamic nestedValue) =>
            MapEntry(nestedKey.toString(), nestedValue),
      );
      final List<dynamic> nestedList = _pickFirstList(nestedMap, keys);
      if (nestedList.isNotEmpty) {
        return nestedList;
      }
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

    if (value is List) {
      final String joined = value
          .map((dynamic item) => item.toString().trim())
          .where((String item) => item.isNotEmpty)
          .join(', ');
      if (joined.isNotEmpty) {
        return joined;
      }
      continue;
    }

    final String text = value.toString().trim();
    if (text.isNotEmpty) {
      return text;
    }
  }

  return '';
}

String _pickFirstStatusString(Map<String, dynamic> json, List<String> keys) {
  for (final String key in keys) {
    final dynamic value = json[key];
    if (value == null) {
      continue;
    }

    final Map<String, dynamic>? mapValue = _asStringKeyedMap(value);
    if (mapValue != null) {
      final String nestedStatus = _pickFirstString(
        mapValue,
        <String>['label', 'name', 'value', 'status', 'current_status', 'state'],
      );
      if (nestedStatus.isNotEmpty && nestedStatus.toLowerCase() != 'null') {
        return nestedStatus;
      }
    }

    final String text = value.toString().trim();
    if (text.isNotEmpty && text.toLowerCase() != 'null') {
      return text;
    }
  }

  return '';
}

String? _pickFirstNullableString(Map<String, dynamic> json, List<String> keys) {
  final String value = _pickFirstString(json, keys);
  return value.isEmpty ? null : value;
}

String _pickFirstPriceString(Map<String, dynamic> json, List<String> keys) {
  for (final String key in keys) {
    final dynamic value = json[key];
    if (value is num) {
      return _normalizePriceText(value.toString());
    }

    if (value is String) {
      final String trimmed = value.trim();
      if (trimmed.isNotEmpty) {
        return _normalizePriceText(trimmed);
      }
    }
  }

  return '0';
}

String _resolveImageUrl(Map<String, dynamic> source) {
  final Map<String, dynamic>? imageMap =
      _asStringKeyedMap(source['image']) ??
      _asStringKeyedMap(source['product_image']);
  final String raw = imageMap != null
      ? _pickFirstString(
          imageMap,
          <String>['url', 'image_url', 'image', 'photo', 'thumbnail', 'path'],
        )
      : _pickFirstString(
          source,
          <String>['product_image', 'image_url', 'image', 'photo', 'thumbnail'],
        );
  return _normalizeImageUrl(raw);
}

String _normalizeImageUrl(String value) {
  final String raw = value.trim();
  if (raw.isEmpty || raw.toLowerCase() == 'null') {
    return '';
  }

  final Uri? parsed = Uri.tryParse(raw);
  if (parsed != null && parsed.hasScheme) {
    return raw;
  }

  if (raw.startsWith('assets/')) {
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

String _normalizePriceText(String value) {
  final String sanitized = value.replaceAll(RegExp(r'[^0-9.]'), '').trim();
  final double? parsed = double.tryParse(sanitized);
  if (parsed == null) {
    return value.trim();
  }

  if (parsed == parsed.truncateToDouble()) {
    return parsed.toStringAsFixed(0);
  }

  return parsed.toStringAsFixed(2);
}

bool _isDraftStatusValue(String value) {
  if (value.isEmpty || value == 'null') {
    return false;
  }

  return value == '0' ||
      value == 'false' ||
      value.contains('draft') ||
      value.contains('inactive') ||
      value.contains('unpublished');
}

bool _isActiveStatusValue(String value) {
  if (value.isEmpty || value == 'null') {
    return false;
  }

  return value == '1' ||
      value == 'true' ||
      value == 'active' ||
      value.contains('published');
}

bool _toBool(dynamic value) {
  if (value is bool) {
    return value;
  }

  if (value is num) {
    return value != 0;
  }

  final String normalized = (value ?? '').toString().trim().toLowerCase();
  return normalized == 'true' ||
      normalized == '1' ||
      normalized == 'success' ||
      normalized == 'ok';
}
