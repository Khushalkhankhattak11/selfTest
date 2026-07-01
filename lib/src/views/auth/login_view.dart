import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_colors.dart';
import '../../viewmodels/auth_view_model.dart';
import '../widgets/auth_widgets.dart';
import 'signup_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthViewModel viewModel) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await viewModel.signIn(_emailController.text, _passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthViewModel>(
      builder: (context, viewModel, _) {
        if (viewModel.showSignup) return const SignupView();

        return Scaffold(
          body: AuthShell(
            visual: const LoginVisualPanel(),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const BrandHeader(
                    title: 'Welcome back!',
                    subtitle:
                        'Please enter your details to access your dashboard.',
                    alignStartOnDesktop: true,
                  ),
                  const SizedBox(height: 24),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        AuthTextField(
                          controller: _emailController,
                          label: 'Email Address',
                          hint: 'name@company.com',
                          icon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                          validator: _requiredEmail,
                        ),
                        const SizedBox(height: 12),
                        AuthTextField(
                          controller: _passwordController,
                          label: 'Password',
                          hint: 'Password',
                          icon: Icons.lock_outline,
                          obscureText: viewModel.obscurePassword,
                          validator: _requiredPassword,
                          suffix: IconButton(
                            onPressed: viewModel.togglePasswordVisibility,
                            icon: Icon(
                              viewModel.obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Checkbox(value: false, onChanged: (_) {}),
                            const Text('Remember Me'),
                            const Spacer(),
                            TextButton(
                              onPressed: () {},
                              child: const Text('Forgot Password?'),
                            ),
                          ],
                        ),
                        if (viewModel.errorMessage != null) ...[
                          const SizedBox(height: 8),
                          ErrorBanner(message: viewModel.errorMessage!),
                        ],
                        const SizedBox(height: 16),
                        PrimaryAuthButton(
                          label: 'Login',
                          icon: Icons.arrow_forward,
                          isLoading: viewModel.isLoading,
                          onPressed: () => _submit(viewModel),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        "Don't have an account? ",
                        style: TextStyle(color: AppColors.onSurfaceVariant),
                      ),
                      TextButton(
                        onPressed: viewModel.showSignupForm,
                        child: const Text('Sign up for free'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const LegalLinks(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String? _requiredEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email is required.';
    if (!text.contains('@')) return 'Enter a valid email.';
    return null;
  }

  String? _requiredPassword(String? value) {
    if ((value ?? '').length < 6) return 'Use at least 6 characters.';
    return null;
  }
}
