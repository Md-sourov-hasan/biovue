import 'package:biovue/core/apiendpoind/api_endpoints.dart';
import 'package:flutter/material.dart';

enum ProfileSettingFieldType { text, email, multiline, password, select }

class ProfileSettingFieldConfig {
  const ProfileSettingFieldConfig({
    required this.key,
    required this.label,
    required this.hint,
    required this.type,
    this.maxLines = 1,
    this.readOnly = false,
    this.options = const <String>[],
  });

  final String key;
  final String label;
  final String hint;
  final ProfileSettingFieldType type;
  final int maxLines;
  final bool readOnly;
  final List<String> options;

  bool get isPassword => type == ProfileSettingFieldType.password;

  TextInputType get keyboardType {
    switch (type) {
      case ProfileSettingFieldType.email:
        return TextInputType.emailAddress;
      case ProfileSettingFieldType.multiline:
        return TextInputType.multiline;
      case ProfileSettingFieldType.select:
      case ProfileSettingFieldType.password:
      case ProfileSettingFieldType.text:
        return TextInputType.text;
    }
  }
}

class ProfileSettingSectionConfig {
  const ProfileSettingSectionConfig({
    required this.title,
    required this.fields,
  });

  final String title;
  final List<ProfileSettingFieldConfig> fields;
}

class ProfileSettingProfileModel {
  const ProfileSettingProfileModel({
    required this.profileId,
    required this.userId,
    required this.name,
    required this.email,
    required this.businessName,
    required this.businessAddress,
    required this.zipcode,
    required this.profServiceType,
    required this.professionType,
    required this.imageUrl,
  });

  final String profileId;
  final String userId;
  final String name;
  final String email;
  final String businessName;
  final String businessAddress;
  final String zipcode;
  final String profServiceType;
  final String professionType;
  final String imageUrl;

  bool get isEmpty =>
      name.isEmpty &&
      email.isEmpty &&
      businessName.isEmpty &&
      businessAddress.isEmpty &&
      zipcode.isEmpty &&
      profServiceType.isEmpty &&
      imageUrl.isEmpty;

  factory ProfileSettingProfileModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? dataMap = _asStringKeyedMap(json['data']);
    final Map<String, dynamic>? userMap =
        _asStringKeyedMap(dataMap?['user']) ?? _asStringKeyedMap(json['user']);
    final Map<String, dynamic>? profileMap =
        _asStringKeyedMap(dataMap?['profile']) ??
            _asStringKeyedMap(userMap?['profile']) ??
            _asStringKeyedMap(json['profile']);

    final Map<String, dynamic> merged = _mergeMaps(<Map<String, dynamic>?>[
      json,
      dataMap,
      userMap,
      profileMap,
    ]);

    return ProfileSettingProfileModel(
      profileId: _pickFirstStringFromMaps(
        <Map<String, dynamic>?>[
          profileMap,
          json,
          dataMap,
        ],
        <String>['id', 'profile_id'],
      ),
      userId: _pickFirstStringFromMaps(
        <Map<String, dynamic>?>[
          profileMap,
          userMap,
          dataMap,
          json,
        ],
        <String>['user_id', 'id'],
      ),
      name: _pickFirstString(
        merged,
        <String>['name', 'supplier_name', 'full_name', 'username'],
      ),
      email: _pickFirstString(merged, <String>['email', 'user_email']),
      businessName: _pickFirstString(
        merged,
        <String>[
          'business_name',
          'company_name',
          'organization_name',
          'brand_name',
          'profession_type',
        ],
      ),
      businessAddress: _pickFirstString(
        merged,
        <String>['business_address', 'address', 'location'],
      ),
      zipcode: _pickFirstString(
        merged,
        <String>['zipcode', 'zip_code', 'postal_code'],
      ),
      profServiceType: _displayProfServiceType(
        _pickFirstString(
          merged,
          <String>['prof_service_type', 'service_type'],
        ),
      ),
      professionType: _pickFirstString(merged, <String>['profession_type']),
      imageUrl: _resolveProfileImageUrl(
        merged,
        <Map<String, dynamic>?>[dataMap, userMap, profileMap],
      ),
    );
  }
}

class ProfileSettingFetchResponseModel {
  const ProfileSettingFetchResponseModel({
    required this.status,
    required this.message,
    this.profile,
  });

  final bool status;
  final String message;
  final ProfileSettingProfileModel? profile;

  factory ProfileSettingFetchResponseModel.fromJson(Map<String, dynamic> json) {
    final ProfileSettingProfileModel profile =
        ProfileSettingProfileModel.fromJson(json);

    return ProfileSettingFetchResponseModel(
      status: _toBool(json['status'] ?? json['success'] ?? true),
      message: _pickFirstString(json, <String>['message', 'detail']),
      profile: profile.isEmpty ? null : profile,
    );
  }
}

class ProfileSettingUpdateRequestModel {
  const ProfileSettingUpdateRequestModel({
    required this.profileId,
    required this.userId,
    required this.userType,
    required this.name,
    required this.email,
    required this.businessName,
    required this.businessAddress,
    required this.zipcode,
    required this.profServiceType,
    this.imagePath,
  });

  final String profileId;
  final String userId;
  final String userType;
  final String name;
  final String email;
  final String businessName;
  final String businessAddress;
  final String zipcode;
  final String profServiceType;
  final String? imagePath;

  bool get hasImage => (imagePath ?? '').trim().isNotEmpty;

  Map<String, dynamic> toJson() {
    final String trimmedProfileId = profileId.trim();
    final String trimmedUserId = userId.trim();
    final String trimmedUserType = userType.trim();
    final String trimmedName = name.trim();
    final String trimmedEmail = email.trim();
    final String trimmedBusinessName = businessName.trim();
    final String trimmedBusinessAddress = businessAddress.trim();
    final String trimmedZipcode = zipcode.trim();
    final String trimmedProfServiceType =
        _apiProfServiceTypeValue(profServiceType);

    return <String, dynamic>{
      'id': trimmedProfileId,
      'user_id': trimmedUserId,
      'user_type': trimmedUserType,
      'name': trimmedName,
      'email': trimmedEmail,
      'profession_type': trimmedBusinessName,
      'business_name': trimmedBusinessName,
      'company_name': trimmedBusinessName,
      'location': trimmedBusinessAddress,
      'business_address': trimmedBusinessAddress,
      'address': trimmedBusinessAddress,
      'zipcode': trimmedZipcode,
      'prof_service_type': trimmedProfServiceType,
    };
  }

  Map<String, String> toMultipartFields() {
    return toJson().map(
      (String key, dynamic value) => MapEntry(key, value.toString()),
    );
  }
}

class ProfileSettingUpdateResponseModel {
  const ProfileSettingUpdateResponseModel({
    required this.status,
    required this.message,
    this.profile,
  });

  final bool status;
  final String message;
  final ProfileSettingProfileModel? profile;

  factory ProfileSettingUpdateResponseModel.fromJson(
      Map<String, dynamic> json) {
    final ProfileSettingProfileModel profile =
        ProfileSettingProfileModel.fromJson(json);

    return ProfileSettingUpdateResponseModel(
      status: _toBool(json['status'] ?? json['success'] ?? true),
      message: _pickFirstString(json, <String>['message', 'detail']),
      profile: profile.isEmpty ? null : profile,
    );
  }
}

class ChangePasswordRequestModel {
  const ChangePasswordRequestModel({
    required this.currentPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  final String currentPassword;
  final String newPassword;
  final String confirmPassword;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'current_password': currentPassword.trim(),
      'new_password': newPassword.trim(),
      'new_password_confirmation': confirmPassword.trim(),
    };
  }
}

class ChangePasswordResponseModel {
  const ChangePasswordResponseModel({
    required this.status,
    required this.message,
  });

  final bool status;
  final String message;

  factory ChangePasswordResponseModel.fromJson(Map<String, dynamic> json) {
    return ChangePasswordResponseModel(
      status: _toBool(json['status'] ?? json['success'] ?? true),
      message: (json['message'] ?? json['detail'] ?? '').toString().trim(),
    );
  }
}

Map<String, dynamic> _mergeMaps(List<Map<String, dynamic>?> maps) {
  final Map<String, dynamic> merged = <String, dynamic>{};

  for (final Map<String, dynamic>? map in maps) {
    if (map == null) {
      continue;
    }
    merged.addAll(map);
  }

  return merged;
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

    final Map<String, dynamic>? nestedMap = _asStringKeyedMap(value);
    if (nestedMap != null) {
      final String nestedValue = _pickFirstString(
        nestedMap,
        <String>['value', 'name', 'label', 'url', 'image_url', 'path'],
      );
      if (nestedValue.isNotEmpty) {
        return nestedValue;
      }
      continue;
    }

    final String text = value.toString().trim();
    if (text.isNotEmpty && text.toLowerCase() != 'null') {
      return text;
    }
  }

  return '';
}

String _pickFirstStringFromMaps(
  List<Map<String, dynamic>?> maps,
  List<String> keys,
) {
  for (final Map<String, dynamic>? map in maps) {
    if (map == null) {
      continue;
    }

    final String value = _pickFirstString(map, keys);
    if (value.isNotEmpty) {
      return value;
    }
  }

  return '';
}

String _resolveProfileImageUrl(
  Map<String, dynamic> merged,
  List<Map<String, dynamic>?> nestedMaps,
) {
  Map<String, dynamic>? imageMap;

  for (final Map<String, dynamic>? nestedMap in nestedMaps) {
    if (nestedMap == null) {
      continue;
    }

    imageMap = _asStringKeyedMap(nestedMap['image']) ??
        _asStringKeyedMap(nestedMap['profile_image']) ??
        _asStringKeyedMap(nestedMap['avatar']) ??
        _asStringKeyedMap(nestedMap['photo']);

    if (imageMap != null) {
      break;
    }
  }

  imageMap ??= _asStringKeyedMap(merged['image']) ??
      _asStringKeyedMap(merged['profile_image']) ??
      _asStringKeyedMap(merged['avatar']) ??
      _asStringKeyedMap(merged['photo']);

  final String raw = imageMap != null
      ? _pickFirstString(
          imageMap,
          <String>['url', 'image_url', 'path', 'image', 'photo'],
        )
      : _pickFirstString(
          merged,
          <String>[
            'image_url',
            'profile_image_url',
            'avatar_url',
            'photo_url',
            'profile_photo_url',
            'image',
            'profile_image',
            'avatar',
            'photo',
          ],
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

String _displayProfServiceType(String value) {
  final String normalized = value.trim().toLowerCase();
  switch (normalized) {
    case 'local':
      return 'Local';
    case 'remote':
      return 'Remote';
    case 'both':
      return 'Both';
    default:
      return value.trim();
  }
}

String _apiProfServiceTypeValue(String value) {
  final String normalized = value.trim().toLowerCase();
  if (normalized == 'local' || normalized == 'remote' || normalized == 'both') {
    return normalized;
  }

  return value.trim();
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
