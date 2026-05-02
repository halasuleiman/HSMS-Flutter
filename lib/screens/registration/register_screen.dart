// lib/screens/registration/register_screen.dart

import 'package:flutter/material.dart';
import 'package:gradproject/core/auth/auth_repository.dart';
import 'package:gradproject/core/constants/app_constants.dart';
import 'package:gradproject/core/validators/validators.dart';
import 'package:gradproject/services/models/register_authorized_member_request.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  // Controllers for form fields
  final _addressController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _dateOfBirthController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Focus nodes for tracking focus
  final _addressFocusNode = FocusNode();
  final _firstNameFocusNode = FocusNode();
  final _lastNameFocusNode = FocusNode();
  final _dateOfBirthFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _phoneFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();
  final AuthRepository _authRepository = AuthRepository();

  // State variables
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _agreeToTerms = false;
  bool _isLoading = false;
  String? _focusedField;

  // Animation controllers
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  // Background animation controllers
  late AnimationController _bgController1;
  late AnimationController _bgController2;
  late AnimationController _bgController3;

  // Password strength
  int _passwordStrength = 0;

  final List<String> _strengthLabels = ['Weak', 'Fair', 'Good', 'Strong'];
  final List<Color> _strengthColors = [
    const Color(0xFFEF4444),
    const Color(0xFFF59E0B),
    const Color(0xFF3BC1A8),
    const Color(0xFF3BC1A8),
  ];

  @override
  void initState() {
    super.initState();

    // Initialize animations
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(parent: _scaleController, curve: Curves.easeOutCubic);

    // Background animation controllers
    _bgController1 = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat(reverse: true);

    _bgController2 = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat(reverse: true);

    _bgController3 = AnimationController(
      duration: const Duration(seconds: 12),
      vsync: this,
    )..repeat(reverse: true);

    _fadeController.forward();
    _scaleController.forward();

    _passwordController.addListener(_updatePasswordStrength);

    // Add focus listeners
    _addFocusListeners();
  }

  void _addFocusListeners() {
    _addressFocusNode.addListener(() {
      setState(() {
        _focusedField = _addressFocusNode.hasFocus ? 'Address' : null;
      });
    });
    _firstNameFocusNode.addListener(() {
      setState(() {
        _focusedField = _firstNameFocusNode.hasFocus ? 'First Name' : null;
      });
    });
    _lastNameFocusNode.addListener(() {
      setState(() {
        _focusedField = _lastNameFocusNode.hasFocus ? 'Last Name' : null;
      });
    });
    _dateOfBirthFocusNode.addListener(() {
      setState(() {
        _focusedField = _dateOfBirthFocusNode.hasFocus ? 'Date of Birth' : null;
      });
    });
    _emailFocusNode.addListener(() {
      setState(() {
        _focusedField = _emailFocusNode.hasFocus ? 'Email Address' : null;
      });
    });
    _phoneFocusNode.addListener(() {
      setState(() {
        _focusedField = _phoneFocusNode.hasFocus ? 'Phone Number' : null;
      });
    });
    _passwordFocusNode.addListener(() {
      setState(() {
        _focusedField = _passwordFocusNode.hasFocus ? 'Password' : null;
      });
    });
    _confirmPasswordFocusNode.addListener(() {
      setState(() {
        _focusedField = _confirmPasswordFocusNode.hasFocus ? 'Confirm Password' : null;
      });
    });
  }

  void _updatePasswordStrength() {
    setState(() {
      final password = _passwordController.text;
      int strength = 0;
      if (password.length >= 8) strength++;
      if (RegExp(r'[a-zA-Z]').hasMatch(password)) strength++;
      if (RegExp(r'[0-9]').hasMatch(password)) strength++;
      if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) strength++;
      _passwordStrength = strength;
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 18 * 365)),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF249E94),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF005461),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _dateOfBirthController.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  DateTime? _parseDateOfBirth() {
    final value = _dateOfBirthController.text.trim();
    if (value.isEmpty) {
      return null;
    }

    return DateTime.tryParse(value);
  }

  Future<void> _handleRegistration() async {
    if (_formKey.currentState!.validate() && _agreeToTerms) {
      setState(() => _isLoading = true);

      final result = await _authRepository.registerAuthorizedMember(
        RegisterAuthorizedMemberRequest(
          name: '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}'.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          phoneNumber: _phoneController.text.trim().isEmpty
              ? null
              : _phoneController.text.trim(),
          address: _addressController.text.trim().isEmpty
              ? null
              : _addressController.text.trim(),
          dateOfBirth: _parseDateOfBirth(),
        ),
      );

      if (mounted) {
        setState(() => _isLoading = false);

        if (result.success) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: const Row(
                children: [
                  Icon(Icons.mark_email_read, color: Color(0xFF249E94), size: 28),
                  SizedBox(width: 12),
                  Text('Verification Email Sent'),
                ],
              ),
              content: Text(
                result.message ??
                    'A verification email has been sent to ${_emailController.text}\n\nPlease verify your email before logging in.',
                style: const TextStyle(height: 1.5),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushReplacementNamed(context, AppConstants.loginRoute);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF249E94),
                  ),
                  child: const Text('OK, Go to Login'),
                ),
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.error ?? 'Registration failed. Please try again.'),
              backgroundColor: const Color(0xFFE76F51),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } else if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please confirm that you are an Authorized Member'),
          backgroundColor: Color(0xFFE76F51),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  Widget _buildAnimatedInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    required FocusNode focusNode,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    VoidCallback? onToggleVisibility,
    bool showVisibilityToggle = false,
    bool isDateField = false,
  }) {
    final isFocused = _focusedField == label;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.identity()..scale(isFocused ? 1.01 : 1.0),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: isFocused
                  ? [
                BoxShadow(
                  color: const Color(0xFF3BC1A8).withOpacity(0.1),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ]
                  : [],
            ),
            child: TextFormField(
              controller: controller,
              focusNode: focusNode,
              obscureText: obscureText,
              keyboardType: keyboardType,
              readOnly: isDateField,
              onTap: isDateField ? () => _selectDate(context) : null,
              decoration: InputDecoration(
                hintText: hint,
                prefixIcon: Icon(icon, size: 20, color: Colors.grey.shade400),
                suffixIcon: showVisibilityToggle
                    ? IconButton(
                  icon: Icon(
                    obscureText ? Icons.visibility_off : Icons.visibility,
                    size: 20,
                    color: Colors.grey.shade400,
                  ),
                  onPressed: onToggleVisibility,
                )
                    : null,
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF0C7779), width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF3BC1A8), width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              validator: validator,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF005461),
        ),
        child: Stack(
          children: [
            // Animated Background Shapes
            _buildAnimatedBackground(),

            // Main Content
            SafeArea(
              child: SingleChildScrollView(
                child: Container(
                  constraints: const BoxConstraints(minHeight: 600),
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: ScaleTransition(
                        scale: _scaleAnimation,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 500),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.25),
                                blurRadius: 50,
                                offset: const Offset(0, 25),
                                spreadRadius: -12,
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  // Header Section
                                  _buildHeader(),

                                  // Divider
                                  Container(
                                    height: 1,
                                    margin: const EdgeInsets.symmetric(vertical: 24),
                                    color: const Color(0xFF0C7779),
                                  ),

                                  // Form Fields
                                  _buildFormFields(),

                                  const SizedBox(height: 24),

                                  // Checkbox Agreement
                                  _buildCheckbox(),

                                  const SizedBox(height: 24),

                                  // Submit Button
                                  _buildSubmitButton(),

                                  const SizedBox(height: 16),

                                  // Login Link
                                  _buildLoginLink(),

                                  const SizedBox(height: 20),

                                  // Footer Note
                                  _buildFooterNote(),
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
            ),

            // Bottom Footer
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 0.5),
                duration: const Duration(milliseconds: 1200),
                builder: (context, opacity, child) {
                  return Opacity(
                    opacity: opacity,
                    child: child,
                  );
                },
                child: const Center(
                  child: Text(
                    'Secured by SHCS • Role: Authorized Member',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return Stack(
      children: [
        AnimatedBuilder(
          animation: _bgController1,
          builder: (context, child) {
            return Transform.scale(
              scale: 1 + _bgController1.value * 0.2,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF3BC1A8).withOpacity(0.1),
                ),
              ),
            );
          },
        ),
        Positioned(
          top: 50,
          right: -50,
          child: AnimatedBuilder(
            animation: _bgController2,
            builder: (context, child) {
              return Transform.scale(
                scale: 1 + _bgController2.value * 0.3,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF3BC1A8).withOpacity(0.08),
                  ),
                ),
              );
            },
          ),
        ),
        Positioned(
          bottom: 100,
          left: -80,
          child: AnimatedBuilder(
            animation: _bgController3,
            builder: (context, child) {
              return Transform.scale(
                scale: 1 + _bgController3.value * 0.4,
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF249E94).withOpacity(0.08),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 500),
          builder: (context, double value, child) {
            return Transform.scale(
              scale: value,
              child: child,
            );
          },
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF3BC1A8).withOpacity(0.1),
              ),
              child: TweenAnimationBuilder(
                tween: Tween<double>(begin: 1, end: 1.05),
                duration: const Duration(seconds: 2),
                curve: Curves.easeInOut,
                builder: (context, double scale, child) {
                  return Transform.scale(
                    scale: scale,
                    child: Stack(
                      children: [
                        const Icon(
                          Icons.person_add_alt_1,
                          size: 40,
                          color: Color(0xFF3BC1A8),
                        ),
                        Positioned(
                          right: -8,
                          bottom: -8,
                          child: TweenAnimationBuilder(
                            tween: Tween<double>(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.elasticOut,
                            builder: (context, double scale, child) {
                              return Transform.scale(
                                scale: scale,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.shield,
                                    size: 16,
                                    color: Color(0xFF3BC1A8),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 600),
          builder: (context, double value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: child,
              ),
            );
          },
          child: const Text(
            'Authorized Member Registration',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 10),
        TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          builder: (context, double value, child) {
            return Opacity(
              opacity: value,
              child: child,
            );
          },
          child: const Text(
            'Register yourself to view patient medical data and receive notifications — with patient permission.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280),
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildFormFields() {
    return Column(
      children: [
        _buildAnimatedInputField(
          label: 'Address',
          hint: 'Enter your address (optional)',
          controller: _addressController,
          icon: Icons.location_on_outlined,
          focusNode: _addressFocusNode,
        ),
        const SizedBox(height: 16),
        _buildAnimatedInputField(
          label: 'First Name',
          hint: 'Enter your first name',
          controller: _firstNameController,
          icon: Icons.person_outline,
          focusNode: _firstNameFocusNode,
          validator: (value) => Validators.validateRequired(value, fieldName: 'First name'),
        ),
        const SizedBox(height: 16),
        _buildAnimatedInputField(
          label: 'Last Name',
          hint: 'Enter your last name',
          controller: _lastNameController,
          icon: Icons.person_outline,
          focusNode: _lastNameFocusNode,
          validator: (value) => Validators.validateRequired(value, fieldName: 'Last name'),
        ),
        const SizedBox(height: 16),
        _buildAnimatedInputField(
          label: 'Date of Birth',
          hint: 'YYYY-MM-DD',
          controller: _dateOfBirthController,
          icon: Icons.calendar_today,
          focusNode: _dateOfBirthFocusNode,
          isDateField: true,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return null;
            }

            if (DateTime.tryParse(value) == null) {
              return 'Please enter a valid date';
            }

            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildAnimatedInputField(
          label: 'Email Address',
          hint: 'username@domain.com',
          controller: _emailController,
          icon: Icons.email_outlined,
          focusNode: _emailFocusNode,
          keyboardType: TextInputType.emailAddress,
          validator: Validators.validateEmail,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4, left: 12),
          child: Row(
            children: [
              Text(
                'username@domain',
                style: TextStyle(
                  fontSize: 11,
                  color: const Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildAnimatedInputField(
          label: 'Phone Number',
          hint: '(555) 123-4567',
          controller: _phoneController,
          icon: Icons.phone_outlined,
          focusNode: _phoneFocusNode,
          keyboardType: TextInputType.phone,
          validator: Validators.validateOptionalPhone,
        ),
        const SizedBox(height: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAnimatedInputField(
              label: 'Password',
              hint: 'Enter your password',
              controller: _passwordController,
              icon: Icons.lock_outline,
              focusNode: _passwordFocusNode,
              obscureText: !_showPassword,
              showVisibilityToggle: true,
              onToggleVisibility: () {
                setState(() {
                  _showPassword = !_showPassword;
                });
              },
              validator: Validators.validatePassword,
            ),
            if (_passwordController.text.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildPasswordStrengthMeter(),
            ],
          ],
        ),
        const SizedBox(height: 16),
        _buildAnimatedInputField(
          label: 'Confirm Password',
          hint: 'Confirm your password',
          controller: _confirmPasswordController,
          icon: Icons.lock_outline,
          focusNode: _confirmPasswordFocusNode,
          obscureText: !_showConfirmPassword,
          showVisibilityToggle: true,
          onToggleVisibility: () {
            setState(() {
              _showConfirmPassword = !_showConfirmPassword;
            });
          },
          validator: (value) => Validators.validateConfirmPassword(
            value,
            _passwordController.text,
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordStrengthMeter() {
    final strengthIndex = _passwordStrength > 0 ? _passwordStrength - 1 : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(4, (index) {
            return Expanded(
              child: Container(
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: index < _passwordStrength
                      ? _strengthColors[strengthIndex]
                      : const Color(0xFFE5E7EB),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Text(
          _passwordStrength > 0 ? _strengthLabels[strengthIndex] : 'Enter password',
          style: TextStyle(
            fontSize: 12,
            color: _passwordStrength > 0 ? _strengthColors[strengthIndex] : const Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          '8+ chars • letters • numbers • special characters',
          style: TextStyle(
            fontSize: 11,
            color: Color(0xFF3BC1A8),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckbox() {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: Checkbox(
              value: _agreeToTerms,
              onChanged: (value) {
                setState(() {
                  _agreeToTerms = value!;
                });
              },
              activeColor: const Color(0xFF3BC1A8),
              side: const BorderSide(color: Color(0xFF0C7779), width: 2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _agreeToTerms = !_agreeToTerms;
                });
              },
              child: const Text(
                'I confirm that I am an Authorized Member and understand that I can only access data of patients who explicitly add me.',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF374151),
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleRegistration,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF249E94),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          shadowColor: const Color(0xFF249E94).withOpacity(0.4),
        ),
        child: _isLoading
            ? const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Register & Verify Email',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginLink() {
    return Center(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () {
            Navigator.pushReplacementNamed(context, AppConstants.loginRoute);
          },
          child: const Text(
            'Already have an account? Login',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF3BC1A8),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooterNote() {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 800),
      builder: (context, double value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            TweenAnimationBuilder(
              tween: Tween<double>(begin: 0, end: 360),
              duration: const Duration(seconds: 2),
              builder: (context, double angle, child) {
                return Transform.rotate(
                  angle: angle * 3.14159 / 180,
                  child: child,
                );
              },
              child: const Icon(
                Icons.lock_outline,
                size: 16,
                color: Color(0xFF0C7779),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'A verification email will be sent. You must verify your email before accessing any patient data.',
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF6B7280),
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _addressController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _dateOfBirthController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _passwordController.removeListener(_updatePasswordStrength);

    // Dispose focus nodes
    _addressFocusNode.dispose();
    _firstNameFocusNode.dispose();
    _lastNameFocusNode.dispose();
    _dateOfBirthFocusNode.dispose();
    _emailFocusNode.dispose();
    _phoneFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();

    // Dispose animation controllers
    _fadeController.dispose();
    _scaleController.dispose();
    _bgController1.dispose();
    _bgController2.dispose();
    _bgController3.dispose();

    super.dispose();
  }
}
