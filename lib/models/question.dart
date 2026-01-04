import 'dart:convert';

class Question {
  final int id;
  final String type;
  final String category;
  final int difficulty;
  final Map<String, dynamic> prompt;
  final Map<String, dynamic> answer;

  Question({
    required this.id,
    required this.type,
    required this.category,
    required this.difficulty,
    required this.prompt,
    required this.answer,
  });

  static Map<String, dynamic> _toMap(dynamic v) {
    if (v is Map<String, dynamic>) return v;
    if (v is Map) return Map<String, dynamic>.from(v);
    if (v is String) return jsonDecode(v) as Map<String, dynamic>;
    return <String, dynamic>{};
  }

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      type: json['type'],
      category: json['category'],
      difficulty: json['difficulty'],
      prompt: _toMap(json['prompt_json'] ?? json['prompt']),
      answer: _toMap(json['answer_json'] ?? json['answer']),
    );
  }
}
