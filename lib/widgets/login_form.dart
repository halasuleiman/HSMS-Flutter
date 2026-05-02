import 'package:flutter/material.dart';
import 'package:gradproject/core/auth/auth_repository.dart';
import 'package:gradproject/core/constants/app_colors.dart';
import 'package:gradproject/core/constants/app_constants.dart';
import 'package:gradproject/core/constants/app_text_styles.dart';
import 'package:gradproject/core/validators/validators.dart';
import 'package:gradproject/core/widgets/animated_input_field.dart';
import 'package:gradproject/core/widgets/gradient_button.dart';
import 'package:gradproject/core/widgets/toast_message.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final AuthRepository _authRepository = AuthRepository();

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _focusedField;

  @override
  void initState() {
    super.initState();
    _emailFocusNode.addListener(() => setState(() => _focusedField = _emailFocusNode.hasFocus ? 'Email' : null));
    _passwordFocusNode.addListener(() => setState(() => _focusedField = _passwordFocusNode.hasFocus ? 'Password' : null));
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final result = await _authRepository.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (mounted) {
        setState(() => _isLoading = false);

        if (result.success) {
          ToastMessage.showSuccess(context, result.message ?? 'Login successful!');
          Navigator.pushReplacementNamed(context, AppConstants.homeRoute);
        } else {
          ToastMessage.showError(context, result.error ?? 'Login failed. Please try again.');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 500),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 30, offset: const Offset(0, 10))],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            Container(
              height: 8,
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [AppColors.primaryLight, AppColors.secondaryTeal, AppColors.deepBlue]),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [AppColors.primaryLight, AppColors.secondaryTeal]),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.health_and_safety, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('SHCS- Health Communication System', style: AppTextStyles.h6),
                          Text('Healthcare Communication System', style: AppTextStyles.overline),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('Welcome!', style: AppTextStyles.h1),
                  const SizedBox(height: 6),
                  const Text('LOGIN TO YOUR ACCOUNT', style: AppTextStyles.overline),
                  const SizedBox(height: 32),
                  AnimatedInputField(
                    label: 'Email Address',
                    hint: 'doctor@hospital.com',
                    controller: _emailController,
                    icon: Icons.email_outlined,
                    focusNode: _emailFocusNode,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.validateEmail,
                  ),
                  const SizedBox(height: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      AnimatedInputField(
                        label: 'Password',
                        hint: 'Enter your password',
                        controller: _passwordController,
                        icon: Icons.lock_outline,
                        focusNode: _passwordFocusNode,
                        obscureText: !_obscurePassword,
                        showVisibilityToggle: true,
                        onToggleVisibility: () => setState(() => _obscurePassword = !_obscurePassword),
                        validator: Validators.validatePassword,
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => Navigator.pushNamed(context, '/forgot-password'),
                        child: const Text('FORGOT PASSWORD?', style: AppTextStyles.labelSmall),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  GradientButton(
                    text: 'LOGIN',
                    onPressed: _handleLogin,
                    isLoading: _isLoading,
                    icon: Icons.login,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('New to our platform? ', style: AppTextStyles.bodySmall),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, AppConstants.registerRoute),
                        child: const Text('Create an account', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primaryAccent)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }
}
