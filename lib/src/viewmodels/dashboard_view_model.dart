import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/exam.dart';
import '../models/question.dart';
import '../models/test_result.dart';
import '../services/firestore_service.dart';

class DashboardViewModel extends ChangeNotifier {
  DashboardViewModel(this._firestoreService);

  final FirestoreService _firestoreService;

  bool _isSubmittingPayment = false;
  bool _isCheckingExam = false;

  bool get isSubmittingPayment => _isSubmittingPayment;
  bool get isCheckingExam => _isCheckingExam;

  Stream<List<Exam>> exams() => _firestoreService.publishedExams();

  Stream<AppUser?> userProfile(String uid) =>
      _firestoreService.userProfile(uid);

  Stream<List<TestResult>> testResults(String uid) =>
      _firestoreService.testResults(uid);

  Future<void> updateProfile({
    required String uid,
    required String name,
    required String phone,
  }) {
    return _firestoreService.updateUserProfile(
      uid: uid,
      name: name,
      phone: phone,
    );
  }

  Future<void> submitPayment({
    required String uid,
    required String userName,
    required String email,
    required Exam exam,
    required String phone,
    required String transactionId,
  }) async {
    _isSubmittingPayment = true;
    notifyListeners();
    try {
      await _firestoreService.submitPayment(
        uid: uid,
        userName: userName,
        email: email,
        exam: exam,
        phone: phone,
        transactionId: transactionId,
      );
    } finally {
      _isSubmittingPayment = false;
      notifyListeners();
    }
  }

  Future<bool> canStartExam(Exam exam) async {
    _isCheckingExam = true;
    notifyListeners();
    try {
      return await _firestoreService.hasUploadedQuestions(exam);
    } finally {
      _isCheckingExam = false;
      notifyListeners();
    }
  }

  Future<QueryDocumentSnapshot<Map<String, dynamic>>?> approvedPaymentForExam({
    required String uid,
    required String examId,
  }) {
    return _firestoreService.approvedPaymentForExam(uid: uid, examId: examId);
  }

  /// Returns just the payment doc ID (or null) — used by the dashboard view
  /// to decide whether to let the user start a paid attempt.
  Future<String?> approvedPaymentIdForExam({
    required String uid,
    required String examId,
  }) async {
    final doc = await _firestoreService.approvedPaymentForExam(
      uid: uid,
      examId: examId,
    );
    return doc?.id;
  }

  Future<int> completedAttemptsForExam({
    required String uid,
    required String examId,
  }) {
    return _firestoreService.completedAttemptsForExam(
      uid: uid,
      examId: examId,
    );
  }

  Future<void> markPaymentUsed({
    required String uid,
    required String paymentId,
  }) {
    return _firestoreService.markPaymentUsed(uid: uid, paymentId: paymentId);
  }

  Future<List<Question>> preparedQuestionsForExam(Exam exam) {
    return _firestoreService.preparedQuestionsForExam(exam);
  }

  Future<void> saveTestResult({
    required String uid,
    required Exam exam,
    required List<Question> questions,
    required Map<int, int> selectedAnswers,
    required int durationMinutes,
  }) {
    return _firestoreService.saveTestResult(
      uid: uid,
      exam: exam,
      questions: questions,
      selectedAnswers: selectedAnswers,
      durationMinutes: durationMinutes,
    );
  }
}