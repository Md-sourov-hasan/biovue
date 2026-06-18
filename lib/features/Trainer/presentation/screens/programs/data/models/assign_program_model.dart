class AssignableClientsResponseModel {
  const AssignableClientsResponseModel({
    required this.status,
    required this.message,
    required this.items,
  });

  final bool status;
  final String message;
  final List<AssignableClientModel> items;

  factory AssignableClientsResponseModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> list = _extractItems(json);

    return AssignableClientsResponseModel(
      status: _toBool(json['status'] ?? json['success']),
      message: (json['message'] ?? '').toString(),
      items: list
          .whereType<Map>()
          .map(
            (Map item) => AssignableClientModel.fromJson(
              item.map(
                (dynamic key, dynamic value) => MapEntry(key.toString(), value),
              ),
            ),
          )
          .where((AssignableClientModel item) => item.id > 0)
          .toList(),
    );
  }

  static List<dynamic> _extractItems(Map<String, dynamic> json) {
    final dynamic rawData = json['data'];

    if (rawData is List) {
      return rawData;
    }

    if (rawData is Map) {
      final Map<String, dynamic> dataMap = rawData.map(
        (dynamic key, dynamic value) => MapEntry(key.toString(), value),
      );

      final dynamic nestedList = dataMap['data'] ??
          dataMap['items'] ??
          dataMap['individuals'] ??
          dataMap['clients'] ??
          dataMap['users'] ??
          dataMap['results'];
      if (nestedList is List) {
        return nestedList;
      }
    }

    final dynamic fallbackList = json['items'] ??
        json['individuals'] ??
        json['clients'] ??
        json['users'] ??
        json['data'];
    if (fallbackList is List) {
      return fallbackList;
    }

    return <dynamic>[];
  }
}

class AssignableClientModel {
  const AssignableClientModel({
    required this.id,
    required this.name,
    required this.email,
  });

  final int id;
  final String name;
  final String email;

  factory AssignableClientModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> merged = <String, dynamic>{
      ...?_asStringKeyedMap(json['user']),
      ...json,
    };

    return AssignableClientModel(
      id: _pickFirstInt(
        merged,
        <String>['user_id', 'client_id', 'id'],
        fallback: 0,
      ),
      name: _pickFirstString(
        merged,
        <String>['name', 'full_name', 'username', 'client_name'],
        fallback: 'Unnamed Client',
      ),
      email: _pickFirstString(
        merged,
        <String>['email', 'user_email', 'client_email', 'gmail'],
        fallback: '',
      ),
    );
  }
}

class AssignProgramUsersRequestModel {
  const AssignProgramUsersRequestModel({
    required this.programSetId,
    required this.userIds,
  });

  final int programSetId;
  final List<int> userIds;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'program_set_id': programSetId,
      'user_ids': userIds,
    };
  }
}

class AssignProgramUsersResponseModel {
  const AssignProgramUsersResponseModel({
    required this.status,
    required this.message,
  });

  final bool status;
  final String message;

  factory AssignProgramUsersResponseModel.fromJson(Map<String, dynamic> json) {
    return AssignProgramUsersResponseModel(
      status: _toBool(json['status'] ?? json['success']),
      message: (json['message'] ?? '').toString(),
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

String _pickFirstString(
  Map<String, dynamic> json,
  List<String> keys, {
  required String fallback,
}) {
  for (final String key in keys) {
    final String value = (json[key] ?? '').toString().trim();
    if (value.isNotEmpty && value.toLowerCase() != 'null') {
      return value;
    }
  }
  return fallback;
}

int _pickFirstInt(
  Map<String, dynamic> json,
  List<String> keys, {
  required int fallback,
}) {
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
  return fallback;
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
