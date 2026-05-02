import 'package:flutter/material.dart';
import 'package:gradproject/core/constants/app_colors.dart';
import 'package:gradproject/core/constants/app_animations.dart';
import 'package:gradproject/core/validators/validators.dart';
import 'package:gradproject/core/widgets/animated_input_field.dart';
import 'package:gradproject/core/widgets/gradient_button.dart';
import 'package:gradproject/core/widgets/toast_message.dart';
import 'package:gradproject/core/widgets/trust_badge.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _emailFocusNode = FocusNode();

  bool _isLoading = false;
  bool _isEmailSent = false;
  String? _focusedField;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();

    _emailFocusNode.addListener(() {
      setState(() => _focusedField = _emailFocusNode.hasFocus ? 'Email' : null);
    });
  }

  Future<void> _handleResetPassword() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isEmailSent = true;
        });
        ToastMessage.showSuccess(context, 'If email exists, reset link sent');
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) Navigator.pop(context);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: AppColors.primaryDark,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 500),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          _buildLockIcon(),
                          const SizedBox(height: 24),
                          const Text('Forgot Password?', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          const Text(
                            'Enter your registered email address and we\'ll send you a password reset link.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: AppColors.textLight),
                          ),
                          const SizedBox(height: 32),
                          AnimatedInputField(
                            label: 'Email Address',
                            hint: 'authorized@example.com',
                            controller: _emailController,
                            icon: Icons.email_outlined,
                            focusNode: _emailFocusNode,
                            keyboardType: TextInputType.emailAddress,
                            validator: Validators.validateEmail,
                          ),
                          const SizedBox(height: 32),
                          GradientButton(
                            text: 'Send Reset Link',
                            onPressed: _handleResetPassword,
                            isLoading: _isLoading,
                            icon: Icons.send,
                          ),
                          const SizedBox(height: 16),
                          _buildBackToLoginLink(),
                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 16),
                          TrustBadge(
                            text: 'For Authorized Members — same reset process applies to all roles',
                            icon: Icons.shield,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLockIcon() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            AppColors.primaryAccent.withOpacity(0.1),
            AppColors.primaryAccent.withOpacity(0.05),
          ],
        ),
      ),
      child: const Icon(Icons.lock_outline, size: 40, color: AppColors.primaryAccent),
    );
  }

  Widget _buildBackToLoginLink() {
    return Center(
      child: TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('← Back to Login', style: TextStyle(color: AppColors.primaryAccent)),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _emailFocusNode.dispose();
    _fadeController.dispose();
    super.dispose();
  }
}