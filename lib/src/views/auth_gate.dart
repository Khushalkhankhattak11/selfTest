import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_colors.dart';
import '../viewmodels/auth_view_model.dart';
import 'auth/login_view.dart';
import 'dashboard/dashboard_view.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.read<AuthViewModel>();
    return StreamBuilder<User?>(
      stream: authViewModel.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return const _AuthenticatedBootstrap();
        }
        return const LoginView();
      },
    );
  }
}

class _AuthenticatedBootstrap extends StatefulWidget {
  const _AuthenticatedBootstrap();

  @override
  State<_AuthenticatedBootstrap> createState() =>
      _AuthenticatedBootstrapState();
}

class _AuthenticatedBootstrapState extends State<_AuthenticatedBootstrap> {
  late Future<void> _ensureUserDocument;

  @override
  void initState() {
    super.initState();
    _ensureUserDocument = context
        .read<AuthViewModel>()
        .ensureCurrentUserDocument();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ensureUserDocument,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: AppColors.surface,
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(
                          Icons.cloud_off_outlined,
                          color: AppColors.error,
                          size: 42,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Firebase profile could not be saved',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton(
                          onPressed: () {
                            setState(() {
                              _ensureUserDocument = context
                                  .read<AuthViewModel>()
                                  .ensureCurrentUserDocument();
                            });
                          },
                          child: const Text('Try Again'),
                        ),
                        TextButton(
                          onPressed: context.read<AuthViewModel>().signOut,
                          child: const Text('Logout'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        return const DashboardView();
      },
    );
  }
}
