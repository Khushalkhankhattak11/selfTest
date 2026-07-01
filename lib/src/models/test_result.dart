import 'package:cloud_firestore/cloud_firestore.dart';

import 'exam.dart';

class TestResult {
  const TestResult({
    required this.id,
    required this.examId,
    required this.examTitle,
    required this.score,
    required this.correct,
    required this.incorrect,
    required this.skipped,
    required this.total,
    required this.durationMinutes,
    required this.subjects,
    this.createdAt,
  });

  final String id;
  final String examId;
  final String examTitle;
  final int score;
  final int correct;
  final int incorrect;
  final int skipped;
  final int total;
  final int durationMinutes;
  final List<SubjectBreakdown> subjects;
  final DateTime? createdAt;

  factory TestResult.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final subjects = (data['subjectBreakdown'] as List<dynamic>? ?? [])
        .whereType<Map<dynamic, dynamic>>()
        .map(
          (item) => SubjectBreakdown(
            subject: '${item['subject'] ?? 'Subject'}',
            mcqs:
                (item['score'] as num?)?.toInt() ??
                (item['correct'] as num?)?.toInt() ??
                (item['mcqs'] as num?)?.toInt() ??
                0,
          ),
        )
        .toList();

    return TestResult(
      id: doc.id,
      examId: '${data['examId'] ?? ''}',
      examTitle: '${data['examTitle'] ?? data['title'] ?? 'Latest Mock Test'}',
      score: (data['score'] as num?)?.toInt() ?? 0,
      correct: (data['correct'] as num?)?.toInt() ?? 0,
      incorrect: (data['incorrect'] as num?)?.toInt() ?? 0,
      skipped: (data['skipped'] as num?)?.toInt() ?? 0,
      total: (data['total'] as num?)?.toInt() ?? 0,
      durationMinutes: (data['durationMinutes'] as num?)?.toInt() ?? 0,
      subjects: subjects,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
