import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Exam {
  const Exam({
    required this.id,
    required this.title,
    required this.category,
    required this.questions,
    required this.status,
    required this.passRate,
    required this.completions,
    required this.totalMcqs,
    required this.subjectBreakdown,
    this.createdAt,
    this.difficulty = 'Standard',
    this.duration = '60m',
    this.icon = Icons.school_outlined,
    this.iconColor = const Color(0xffb6c7eb),
    this.iconBackground = const Color(0xff1a2b48),
    this.footer,
    this.featured = false,
  });

  final String id;
  final String title;
  final String category;
  final String status;
  final int passRate;
  final int completions;
  final String difficulty;
  final int questions;
  final int totalMcqs;
  final String duration;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final List<SubjectBreakdown> subjectBreakdown;
  final DateTime? createdAt;
  final String? footer;
  final bool featured;

  factory Exam.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final breakdown = (data['subjectBreakdown'] as List<dynamic>? ?? [])
        .whereType<Map<dynamic, dynamic>>()
        .map(
          (item) => SubjectBreakdown(
            subject: '${item['subject'] ?? 'Subject'}',
            mcqs: (item['mcqs'] as num?)?.toInt() ?? 0,
          ),
        )
        .toList();
    final category = '${data['category'] ?? 'Mock Test'}';
    final totalMcqs =
        (data['totalMcqs'] as num?)?.toInt() ??
        (data['questions'] as num?)?.toInt() ??
        breakdown.fold<int>(0, (total, item) => total + item.mcqs);

    return Exam(
      id: doc.id,
      title: '${data['title'] ?? 'Untitled Exam'}',
      category: category,
      status: '${data['status'] ?? 'Draft'}',
      passRate: (data['passRate'] as num?)?.toInt() ?? 0,
      completions: (data['completions'] as num?)?.toInt() ?? 0,
      questions: (data['questions'] as num?)?.toInt() ?? totalMcqs,
      totalMcqs: totalMcqs,
      subjectBreakdown: breakdown,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      duration: '${data['duration'] ?? _durationFor(totalMcqs)}',
      difficulty: _difficultyFromData(data, totalMcqs),
      footer: '$totalMcqs MCQs',
      featured: category.toLowerCase().contains('daily'),
      icon: _iconFor(category),
      iconColor: _iconColorFor(category),
      iconBackground: _iconBackgroundFor(category),
    );
  }

  static String _durationFor(int totalMcqs) {
    if (totalMcqs >= 100) return '120m';
    if (totalMcqs >= 50) return '60m';
    return '30m';
  }

  static String _difficultyFor(int totalMcqs) {
    if (totalMcqs >= 100) return 'Difficult';
    if (totalMcqs >= 50) return 'Medium';
    return 'Easy';
  }

  static String _difficultyFromData(Map<String, dynamic> data, int totalMcqs) {
    final raw = '${data['difficulty'] ?? data['level'] ?? ''}'.trim();
    if (raw.isEmpty) return _difficultyFor(totalMcqs);
    final value = raw.toLowerCase();
    if (value.contains('easy') || value.contains('beginner')) return 'Easy';
    if (value.contains('medium') || value.contains('intermediate')) {
      return 'Medium';
    }
    if (value.contains('hard') ||
        value.contains('difficult') ||
        value.contains('advanced')) {
      return 'Difficult';
    }
    return raw;
  }

  static IconData _iconFor(String category) {
    final value = category.toLowerCase();
    if (value.contains('daily')) return Icons.today_outlined;
    if (value.contains('technical')) return Icons.terminal;
    return Icons.school_outlined;
  }

  static Color _iconColorFor(String category) {
    return category.toLowerCase().contains('daily')
        ? const Color(0xff006f64)
        : const Color(0xffb6c7eb);
  }

  static Color _iconBackgroundFor(String category) {
    return category.toLowerCase().contains('daily')
        ? const Color(0xff6df5e1)
        : const Color(0xff1a2b48);
  }
}

class SubjectBreakdown {
  const SubjectBreakdown({required this.subject, required this.mcqs});

  final String subject;
  final int mcqs;
}
