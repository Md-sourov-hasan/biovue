class UserPaymentHistoryUser {
  const UserPaymentHistoryUser({
    required this.id,
    required this.name,
    required this.email,
  });

  final int id;
  final String name;
  final String email;

  factory UserPaymentHistoryUser.fromJson(Map<String, dynamic> json) {
    return UserPaymentHistoryUser(
      id: _toInt(json['id']) ?? 0,
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
    );
  }
}

class UserPaymentHistoryPlan {
  const UserPaymentHistoryPlan({
    required this.id,
    required this.name,
    required this.planType,
    required this.billingCycle,
    required this.price,
    required this.features,
  });

  final int id;
  final String name;
  final String planType;
  final String billingCycle;
  final String price;
  final List<String> features;

  factory UserPaymentHistoryPlan.fromJson(Map<String, dynamic> json) {
    return UserPaymentHistoryPlan(
      id: _toInt(json['id']) ?? 0,
      name: (json['name'] ?? '').toString(),
      planType: (json['plan_type'] ?? '').toString(),
      billingCycle: (json['billing_cycle'] ?? '').toString(),
      price: (json['price'] ?? '').toString(),
      features: _toStringList(json['features']),
    );
  }
}

class UserPaymentHistoryEntry {
  const UserPaymentHistoryEntry({
    required this.id,
    required this.amount,
    required this.currency,
    required this.status,
    required this.billing,
    required this.paymentMethod,
    required this.transactionId,
    required this.createdAt,
    required this.updatedAt,
    required this.endDate,
    required this.plan,
  });

  final int id;
  final String amount;
  final String currency;
  final String status;
  final String billing;
  final String paymentMethod;
  final String transactionId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? endDate;
  final UserPaymentHistoryPlan? plan;

  String get normalizedStatus => status.trim().toLowerCase();
  String get planName => plan?.name.trim().isNotEmpty == true ? plan!.name : 'Plan';
  String get displayAmount =>
      '${currency.trim().toUpperCase()} ${_normalizePrice(amount)}';
  String get displayBilling =>
      billing.trim().isEmpty ? 'Billing unavailable' : _titleCase(billing);
  String get displayPaymentMethod => paymentMethod.trim().isEmpty
      ? 'Payment method unavailable'
      : _titleCase(paymentMethod);
  String get shortTransactionId {
    final String trimmed = transactionId.trim();
    if (trimmed.length <= 18) return trimmed;
    return '${trimmed.substring(0, 8)}...${trimmed.substring(trimmed.length - 6)}';
  }

  String get displayCreatedAt => _formatDate(createdAt);
  String get displayUpdatedAt => _formatDate(updatedAt);
  String get displayEndDate => endDate == null ? 'N/A' : _formatDate(endDate);

  factory UserPaymentHistoryEntry.fromJson(Map<String, dynamic> json) {
    return UserPaymentHistoryEntry(
      id: _toInt(json['id']) ?? 0,
      amount: (json['amount'] ?? '').toString(),
      currency: (json['currency'] ?? 'usd').toString(),
      status: (json['status'] ?? '').toString(),
      billing: (json['billing'] ?? '').toString(),
      paymentMethod: (json['payment_method'] ?? '').toString(),
      transactionId: (json['transaction_id'] ?? '').toString(),
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
      endDate: _toDateTime(json['end_date']),
      plan: json['plan'] is Map<String, dynamic>
          ? UserPaymentHistoryPlan.fromJson(json['plan'] as Map<String, dynamic>)
          : json['plan'] is Map
              ? UserPaymentHistoryPlan.fromJson(
                  Map<String, dynamic>.from(json['plan'] as Map),
                )
              : null,
    );
  }

  static DateTime? _toDateTime(dynamic value) {
    final String raw = (value ?? '').toString().trim();
    if (raw.isEmpty || raw.toLowerCase() == 'null') {
      return null;
    }
    return DateTime.tryParse(raw);
  }

  static String _normalizePrice(String raw) {
    final double? value = double.tryParse(raw);
    if (value == null) return raw;
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }

  static String _titleCase(String value) {
    final List<String> parts = value
        .split(RegExp(r'[_\s-]+'))
        .where((String part) => part.trim().isNotEmpty)
        .toList();
    return parts
        .map(
          (String part) =>
              '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  static String _formatDate(DateTime? value) {
    if (value == null) return 'N/A';
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final String month = months[value.month - 1];
    final String day = value.day.toString().padLeft(2, '0');
    final String hour = value.hour.toString().padLeft(2, '0');
    final String minute = value.minute.toString().padLeft(2, '0');
    return '$month $day, ${value.year} • $hour:$minute';
  }
}

class UserPaymentHistoryResponse {
  const UserPaymentHistoryResponse({
    required this.user,
    required this.latestPayment,
    required this.history,
  });

  final UserPaymentHistoryUser? user;
  final UserPaymentHistoryEntry? latestPayment;
  final List<UserPaymentHistoryEntry> history;

  factory UserPaymentHistoryResponse.fromJson(Map<String, dynamic> json) {
    return UserPaymentHistoryResponse(
      user: json['user'] is Map<String, dynamic>
          ? UserPaymentHistoryUser.fromJson(json['user'] as Map<String, dynamic>)
          : json['user'] is Map
              ? UserPaymentHistoryUser.fromJson(
                  Map<String, dynamic>.from(json['user'] as Map),
                )
              : null,
      latestPayment: json['latest_payment'] is Map<String, dynamic>
          ? UserPaymentHistoryEntry.fromJson(
              json['latest_payment'] as Map<String, dynamic>,
            )
          : json['latest_payment'] is Map
              ? UserPaymentHistoryEntry.fromJson(
                  Map<String, dynamic>.from(json['latest_payment'] as Map),
                )
              : null,
      history: json['payment_history'] is List
          ? (json['payment_history'] as List)
              .whereType<dynamic>()
              .map(
                (dynamic item) => item is Map<String, dynamic>
                    ? UserPaymentHistoryEntry.fromJson(item)
                    : UserPaymentHistoryEntry.fromJson(
                        Map<String, dynamic>.from(item as Map),
                      ),
              )
              .toList()
          : const <UserPaymentHistoryEntry>[],
    );
  }
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}

List<String> _toStringList(dynamic value) {
  if (value is List) {
    return value.map((dynamic item) => item.toString()).toList();
  }
  return const <String>[];
}
