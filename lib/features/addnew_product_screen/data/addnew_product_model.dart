class AddNewProductModel {
  const AddNewProductModel({
    required this.productName,
    required this.category,
    required this.description,
    required this.price,
    required this.redirectUrl,
    required this.imagePath,
    required this.isDraft,
  });

  final String productName;
  final String category;
  final String description;
  final String price;
  final String redirectUrl;
  final String? imagePath;
  final bool isDraft;

  bool get hasImage => imagePath != null && imagePath!.trim().isNotEmpty;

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

class AddNewProductResponseModel {
  const AddNewProductResponseModel({
    required this.status,
    required this.message,
    this.productId,
    this.productName,
    this.imageUrl,
  });

  final bool status;
  final String message;
  final String? productId;
  final String? productName;
  final String? imageUrl;

  factory AddNewProductResponseModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? nestedProduct =
        _asStringKeyedMap(json['data']) ??
        _asStringKeyedMap(json['product']) ??
        _asStringKeyedMap(json['item']);

    final Map<String, dynamic> source = nestedProduct ?? json;

    return AddNewProductResponseModel(
      status: _toBool(json['status'] ?? json['success'] ?? true),
      message: (json['message'] ?? json['detail'] ?? '').toString(),
      productId: _pickFirstString(
        source,
        <String>['id', 'product_id', 'uuid'],
      ),
      productName: _pickFirstString(
        source,
        <String>['name', 'product_name', 'title'],
      ),
      imageUrl: _pickFirstString(
        source,
        <String>['image', 'image_url', 'thumbnail', 'photo'],
      ),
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

String? _pickFirstString(Map<String, dynamic> json, List<String> keys) {
  for (final String key in keys) {
    final dynamic value = json[key];
    if (value == null) {
      continue;
    }

    final String text = value.toString().trim();
    if (text.isNotEmpty) {
      return text;
    }
  }

  return null;
}

bool _toBool(dynamic value) {
  if (value is bool) {
    return value;
  }

  if (value is num) {
    return value != 0;
  }

  final String text = (value ?? '').toString().trim().toLowerCase();
  return text == 'true' || text == '1' || text == 'success' || text == 'ok';
}
