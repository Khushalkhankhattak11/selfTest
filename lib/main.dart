import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'src/services/auth_service.dart';
import 'src/services/firestore_service.dart';
import 'src/theme/app_theme.dart';
import 'src/viewmodels/auth_view_model.dart';
import 'src/viewmodels/dashboard_view_model.dart';
import 'src/views/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SelfStudyApp());
}

class SelfStudyApp extends StatelessWidget {
  const SelfStudyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<FirestoreService>(create: (_) => FirestoreService()),
        Provider<AuthService>(
          create: (context) =>
              AuthService(firestoreService: context.read<FirestoreService>()),
        ),
        ChangeNotifierProvider<AuthViewModel>(
          create: (context) => AuthViewModel(context.read<AuthService>()),
        ),
        ChangeNotifierProvider<DashboardViewModel>(
          create: (context) =>
              DashboardViewModel(context.read<FirestoreService>()),
        ),
      ],
      child: MaterialApp(
        title: 'EduPrep Pro',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const AuthGate(),
      ),
    );
  }
}
