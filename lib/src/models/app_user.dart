import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.phone,
    this.plan = 'Free',
    this.paymentStatus = 'none',
  });

  final String uid;
  final String name;
  final String email;
  final String? phone;
  final String plan;
  final String paymentStatus;

  factory AppUser.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AppUser(
      uid: doc.id,
      name: '${data['name'] ?? data['displayName'] ?? 'Student'}',
      email: '${data['email'] ?? ''}',
      phone: data['phone'] as String?,
      plan: '${data['plan'] ?? 'Free'}',
      paymentStatus: '${data['paymentStatus'] ?? 'none'}',
    );
  }
}
