import 'package:cloud_firestore/cloud_firestore.dart';

class Question {
  const Question({
    required this.id,
    required this.exam,
    required this.subject,
    required this.difficulty,
    required this.prompt,
    required this.options,
    required this.answerIndex,
    this.createdAt,
  });

  final String id;
  final String exam;
  final String subject;
  final String difficulty;
  final String prompt;
  final List<String> options;
  final int answerIndex;
  final DateTime? createdAt;

  factory Question.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Question(
      id: doc.id,
      exam: '${data['exam'] ?? ''}',
      subject: '${data['subject'] ?? 'General'}',
      difficulty: '${data['difficulty'] ?? 'Medium'}',
      prompt: '${data['prompt'] ?? ''}',
      options: (data['options'] as List<dynamic>? ?? [])
          .map((option) => '$option')
          .toList(),
      answerIndex: (data['answerIndex'] as num?)?.toInt() ?? -1,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
