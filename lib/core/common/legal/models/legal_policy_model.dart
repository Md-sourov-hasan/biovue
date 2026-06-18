class LegalPolicySection {
  const LegalPolicySection({
    required this.id,
    required this.heading,
    required this.content,
  });

  final int id;
  final String heading;
  final String content;

  factory LegalPolicySection.fromJson(Map<String, dynamic> json) {
    return LegalPolicySection(
      id: (json['id'] as num?)?.toInt() ?? 0,
      heading: (json['heading'] ?? '').toString().trim(),
      content: (json['content'] ?? '').toString().trim(),
    );
  }
}

class LegalPolicyModel {
  const LegalPolicyModel({
    required this.id,
    required this.title,
    required this.sections,
  });

  final int id;
  final String title;
  final List<LegalPolicySection> sections;

  factory LegalPolicyModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> data =
        (json['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final List<dynamic> content =
        data['content'] as List<dynamic>? ?? <dynamic>[];

    return LegalPolicyModel(
      id: (data['id'] as num?)?.toInt() ?? 0,
      title: (data['title'] ?? 'Terms and Conditions').toString().trim(),
      sections: content
          .whereType<Map<String, dynamic>>()
          .map(LegalPolicySection.fromJson)
          .toList(growable: false),
    );
  }
}
