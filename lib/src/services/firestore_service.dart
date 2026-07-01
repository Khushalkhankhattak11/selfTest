import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../models/exam.dart';
import '../models/question.dart';
import '../models/test_result.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Stream<List<Exam>> publishedExams() {
    return _firestore.collection('exams').snapshots().map((snapshot) {
      final exams = snapshot.docs
          .map(Exam.fromFirestore)
          .where((exam) => exam.status.toLowerCase().trim() == 'published')
          .toList();
      exams.sort((a, b) {
        final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
      return exams;
    });
  }

  Stream<AppUser?> userProfile(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? AppUser.fromFirestore(doc) : null);
  }

  Stream<List<TestResult>> testResults(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('testResults')
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(TestResult.fromFirestore).toList(),
        );
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> payments(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('payments')
        .orderBy('createdAt', descending: true)
        .limit(5)
        .snapshots();
  }

  Future<void> ensureUserDocument(User user, {String? name}) async {
    final ref = _firestore.collection('users').doc(user.uid);
    final snapshot = await ref.get();
    final payload = {
      'uid': user.uid,
      'email': user.email,
      'name': name?.trim().isNotEmpty == true
          ? name!.trim()
          : user.displayName ?? 'Student',
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (snapshot.exists) {
      await ref.set(payload, SetOptions(merge: true));
    } else {
      await ref.set({
        ...payload,
        'plan': 'Free',
        'paymentStatus': 'none',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> updateUserProfile({
    required String uid,
    required String name,
    required String phone,
  }) {
    return _firestore.collection('users').doc(uid).set({
      'name': name.trim(),
      'phone': phone.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Stores a payment under users/{uid}/payments with status "pending".
  /// An admin later flips `status` to "approved" (e.g. from the Firebase
  /// console or an admin screen) after verifying the transaction ID.
  Future<void> submitPayment({
    required String uid,
    required String userName,
    required String email,
    required Exam exam,
    required String phone,
    required String transactionId,
  }) async {
    final userRef = _firestore.collection('users').doc(uid);

    await userRef.collection('payments').add({
      'uid': uid,
      'userName': userName.trim(),
      'email': email.trim(),
      'examId': exam.id,
      'examTitle': exam.title,
      'amount': 100,
      'currency': 'PKR',
      'phone': phone.trim(),
      'transactionId': transactionId.trim(),
      'status': 'pending',
      'method': 'Nayapay',
      'createdAt': FieldValue.serverTimestamp(),
    });

    await userRef.set({
      'phone': phone.trim(),
      'paymentStatus': 'pending',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<QueryDocumentSnapshot<Map<String, dynamic>>?> approvedPaymentForExam({
    required String uid,
    required String examId,
  }) async {
    final approvedStatus = await _firestore
        .collection('users')
        .doc(uid)
        .collection('payments')
        .where('examId', isEqualTo: examId)
        .where('status', isEqualTo: 'approved')
        .limit(1)
        .get();
    if (approvedStatus.docs.isNotEmpty) return approvedStatus.docs.first;

    final approvedBoolean = await _firestore
        .collection('users')
        .doc(uid)
        .collection('payments')
        .where('examId', isEqualTo: examId)
        .where('paymentStatus', isEqualTo: true)
        .limit(1)
        .get();
    return approvedBoolean.docs.isEmpty ? null : approvedBoolean.docs.first;
  }

  Future<void> markPaymentUsed({
    required String uid,
    required String paymentId,
  }) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('payments')
        .doc(paymentId)
        .set({
          'status': 'used',
          'paymentStatus': false,
          'usedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  /// Counts how many times this user has completed (submitted) this exam,
  /// used to gate the "5 free attempts" limit before payment is required.
  Future<int> completedAttemptsForExam({
    required String uid,
    required String examId,
  }) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('testResults')
        .where('examId', isEqualTo: examId)
        .get();
    return snapshot.docs.length;
  }

  Future<bool> hasUploadedQuestions(Exam exam) async {
    final subcollectionQuestions = await _firestore
        .collection('exams')
        .doc(exam.id)
        .collection('questions')
        .limit(1)
        .get();
    if (subcollectionQuestions.docs.isNotEmpty) return true;

    final topLevelQuestions = await _firestore
        .collection('questions')
        .where('exam', isEqualTo: exam.title)
        .limit(1)
        .get();
    if (topLevelQuestions.docs.isNotEmpty) return true;

    final subjectQuestions = await _firestore
        .collection('questions')
        .where('subject', isEqualTo: exam.title)
        .limit(1)
        .get();
    return subjectQuestions.docs.isNotEmpty;
  }

  Future<List<Question>> preparedQuestionsForExam(Exam exam) async {
    final byExam = await _firestore
        .collection('questions')
        .where('exam', isEqualTo: exam.title)
        .get();
    final bySubject = await _firestore
        .collection('questions')
        .where('subject', isEqualTo: exam.title)
        .get();

    final questionMap = <String, Question>{};
    for (final doc in [...byExam.docs, ...bySubject.docs]) {
      final question = Question.fromFirestore(doc);
      if (question.prompt.trim().isEmpty || question.options.length < 2) {
        continue;
      }
      questionMap[question.id] = question;
    }

    final allQuestions = questionMap.values.toList();
    if (allQuestions.isEmpty) return const [];

    final title = exam.title.toLowerCase().trim();
    final subjectMatches = allQuestions
        .where((question) => question.subject.toLowerCase().trim() == title)
        .toList();
    final candidateQuestions =
        title == 'sst preparation' || subjectMatches.isEmpty
        ? allQuestions
        : subjectMatches;

    return _randomizedSelection(candidateQuestions, exam);
  }

  Future<void> saveTestResult({
    required String uid,
    required Exam exam,
    required List<Question> questions,
    required Map<int, int> selectedAnswers,
    required int durationMinutes,
  }) async {
    var correct = 0;
    var incorrect = 0;
    var skipped = 0;
    final subjectCorrect = <String, int>{};

    for (var index = 0; index < questions.length; index++) {
      final question = questions[index];
      final selected = selectedAnswers[index];
      if (selected == null) {
        skipped++;
      } else if (selected == question.answerIndex) {
        correct++;
        subjectCorrect.update(
          question.subject,
          (value) => value + 1,
          ifAbsent: () => 1,
        );
      } else {
        incorrect++;
      }
    }

    final total = questions.isEmpty ? 1 : questions.length;
    await _firestore.collection('users').doc(uid).collection('testResults').add(
      {
        'examId': exam.id,
        'examTitle': exam.title,
        'score': ((correct / total) * 100).round(),
        'correct': correct,
        'incorrect': incorrect,
        'skipped': skipped,
        'total': questions.length,
        'durationMinutes': durationMinutes,
        'subjectBreakdown': subjectCorrect.entries
            .map((entry) => {'subject': entry.key, 'score': entry.value})
            .toList(),
        'createdAt': FieldValue.serverTimestamp(),
      },
    );
  }

  List<Question> _randomizedSelection(List<Question> questions, Exam exam) {
    final random = Random();
    final selected = <Question>[];
    final usedIds = <String>{};

    if (exam.subjectBreakdown.isNotEmpty) {
      for (final subjectPlan in exam.subjectBreakdown) {
        final subjectQuestions =
            questions
                .where(
                  (question) =>
                      question.subject.toLowerCase().trim() ==
                      subjectPlan.subject.toLowerCase().trim(),
                )
                .toList()
              ..shuffle(random);
        for (final question in subjectQuestions.take(subjectPlan.mcqs)) {
          if (usedIds.add(question.id)) selected.add(question);
        }
      }
    }

    final targetCount = exam.totalMcqs > 0
        ? exam.totalMcqs
        : exam.questions > 0
        ? exam.questions
        : questions.length;
    final remaining =
        questions.where((question) => !usedIds.contains(question.id)).toList()
          ..shuffle(random);

    for (final question in remaining) {
      if (selected.length >= targetCount) break;
      selected.add(question);
    }

    selected.shuffle(random);
    return selected.take(targetCount).toList();
  }
}