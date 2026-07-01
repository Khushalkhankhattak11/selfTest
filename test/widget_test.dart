import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:selfstudy/src/models/exam.dart';

void main() {
  test('exam model stores dashboard card data', () {
    const exam = Exam(
      id: 'nZBbYAK3wBKW4jD1mrTr',
      title: 'SST General - Primary Prep',
      category: 'Standardized',
      status: 'Published',
      passRate: 50,
      completions: 0,
      difficulty: 'Hard',
      questions: 100,
      totalMcqs: 100,
      duration: '120m',
      icon: Icons.school_outlined,
      iconColor: Colors.white,
      iconBackground: Colors.black,
      subjectBreakdown: [SubjectBreakdown(subject: 'English', mcqs: 30)],
      featured: true,
    );

    expect(exam.title, 'SST General - Primary Prep');
    expect(exam.questions, 100);
    expect(exam.featured, isTrue);
  });
}
