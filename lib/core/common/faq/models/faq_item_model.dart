class FaqItemModel {
  const FaqItemModel({
    required this.id,
    required this.question,
    required this.answer,
    required this.isActive,
  });

  final int id;
  final String question;
  final String answer;
  final bool isActive;

  factory FaqItemModel.fromJson(Map<String, dynamic> json) {
    return FaqItemModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      question: (json['question'] ?? '').toString().trim(),
      answer: (json['answer'] ?? '').toString().trim(),
      isActive: (json['is_active'] ?? 0).toString() == '1',
    );
  }
}
