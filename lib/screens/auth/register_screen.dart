import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String _selectedProgram = AppConstants.programs.first;
  int _selectedYear = 1;
  int _currentStep = 0;

  @override
  void dispose() {
    _fullNameController.dispose();
    _studentIdController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.register(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      fullName: _fullNameController.text.trim(),
      studentId: _studentIdController.text.trim(),
      program: _selectedProgram,
      year: _selectedYear,
    );
    if (success && mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(s.registerTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/login'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStepIndicator(s),
                const SizedBox(height: 32),
                if (_currentStep == 0) _buildPersonalInfo(s),
                if (_currentStep == 1) _buildAcademicInfo(s),
                if (_currentStep == 2) _buildCredentials(s),
                const SizedBox(height: 24),
                _buildErrorMessage(),
                const SizedBox(height: 8),
                _buildNavigationButtons(s),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () => context.go('/login'),
                    child: Text(s.alreadyAccount),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator(AppStrings s) {
    final steps = [s.stepPersonal, s.stepStudies, s.stepAccess];
    return Row(
      children: List.generate(steps.length, (i) {
        final isActive = i == _currentStep;
        final isDone = i < _currentStep;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        color: (isDone || isActive) ? AppTheme.primary : AppTheme.divider,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: isDone
                            ? const Icon(Icons.check, color: Colors.white, size: 16)
                            : Text('${i + 1}',
                                style: TextStyle(
                                  color: isActive ? Colors.white : AppTheme.textSecondary,
                                  fontWeight: FontWeight.w700, fontSize: 13,
                                )),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(steps[i],
                        style: TextStyle(
                          fontSize: 11,
                          color: isActive ? AppTheme.primary : AppTheme.textSecondary,
                          fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                        )),
                  ],
                ),
              ),
              if (i < steps.length - 1)
                Expanded(
                  child: Container(
                    height: 2,
                    margin: const EdgeInsets.only(bottom: 20),
                    color: isDone ? AppTheme.primary : AppTheme.divider,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildPersonalInfo(AppStrings s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.personalInfoTitle,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
        const SizedBox(height: 4),
        Text(s.personalInfoSub,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 24),
        CustomTextField(
          label: s.fullNameLabel,
          hint: s.fullNameHint,
          controller: _fullNameController,
          prefixIcon: Icons.person_outline,
          validator: (v) => (v == null || v.trim().length < 3) ? s.fullNameRequired : null,
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: s.studentIdLabel,
          hint: '191234',
          controller: _studentIdController,
          keyboardType: TextInputType.number,
          prefixIcon: Icons.badge_outlined,
          validator: (v) => (v == null || v.isEmpty) ? s.studentIdRequired : null,
        ),
      ],
    );
  }

  Widget _buildAcademicInfo(AppStrings s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.academicTitle,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
        const SizedBox(height: 4),
        Text(s.academicSub,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 24),
        Text(s.programLabel,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
        const SizedBox(height: 8),
        RadioGroup<String>(
          groupValue: _selectedProgram,
          onChanged: (v) { if (v != null) setState(() => _selectedProgram = v); },
          child: Column(
            children: AppConstants.programs
                .map((p) => RadioListTile<String>(
                      value: p,
                      title: Text(p, style: const TextStyle(fontSize: 14)),
                      activeColor: AppTheme.primary,
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 16),
        Text(s.yearOfStudyLabel,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textSecondary)),
        const SizedBox(height: 8),
        Row(
          children: AppConstants.years
              .map((y) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('$y ${s.yearSuffix}'),
                      selected: _selectedYear == y,
                      onSelected: (sel) { if (sel) setState(() => _selectedYear = y); },
                      selectedColor: AppTheme.primary.withValues(alpha: 0.15),
                      labelStyle: TextStyle(
                        color: _selectedYear == y ? AppTheme.primary : AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildCredentials(AppStrings s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.credentialsTitle,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
        const SizedBox(height: 4),
        Text(s.credentialsSub,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 24),
        CustomTextField(
          label: s.emailLabel,
          hint: 'student@students.finki.ukim.mk',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: Icons.email_outlined,
          validator: (v) {
            if (v == null || v.isEmpty) return s.emailRequired;
            if (!v.contains('@')) return s.emailInvalid;
            return null;
          },
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: s.passwordLabel,
          controller: _passwordController,
          isPassword: true,
          prefixIcon: Icons.lock_outline,
          validator: (v) {
            if (v == null || v.isEmpty) return s.passwordRequired;
            if (v.length < 6) return s.passwordMinChars;
            return null;
          },
        ),
        const SizedBox(height: 16),
        CustomTextField(
          label: s.confirmPasswordLabel,
          controller: _confirmPasswordController,
          isPassword: true,
          prefixIcon: Icons.lock_outline,
          validator: (v) =>
              (v != _passwordController.text) ? s.passwordMismatch : null,
        ),
      ],
    );
  }

  Widget _buildErrorMessage() {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.errorMessage == null) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: AppTheme.error.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(Icons.error_outline, color: AppTheme.error, size: 18),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(auth.errorMessage!,
                      style: const TextStyle(color: AppTheme.error, fontSize: 13))),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNavigationButtons(AppStrings s) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (_currentStep < 2) {
          return Row(
            children: [
              if (_currentStep > 0) ...[
                Expanded(
                  child: SecondaryButton(
                    label: s.back,
                    onPressed: () => setState(() => _currentStep--),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: PrimaryButton(
                  label: s.next,
                  onPressed: () => setState(() => _currentStep++),
                  icon: Icons.arrow_forward,
                ),
              ),
            ],
          );
        }
        return Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: s.back,
                onPressed: () => setState(() => _currentStep--),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryButton(
                label: s.registerLink,
                isLoading: auth.isLoading,
                onPressed: _register,
                icon: Icons.how_to_reg,
              ),
            ),
          ],
        );
      },
    );
  }
}
