import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    if (success && mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 60),
                _buildHeader(s),
                const SizedBox(height: 48),
                _buildForm(s),
                const SizedBox(height: 24),
                _buildSignInButton(s),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {},
                  child: Text(s.forgotPassword),
                ),
                const SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(s.noAccount,
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                    TextButton(
                      onPressed: () => context.go('/register'),
                      child: Text(s.registerLink),
                    ),
                  ],
                ),
                _buildLanguageToggle(s),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AppStrings s) {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(Icons.school, color: Colors.white, size: 44),
        ),
        const SizedBox(height: 20),
        const Text(
          AppConstants.appName,
          style: TextStyle(
            fontSize: 28, fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary, letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(s.appSubtitle, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
      ],
    );
  }

  Widget _buildForm(AppStrings s) {
    return Column(
      children: [
        CustomTextField(
          label: s.emailLabel,
          hint: s.emailHint,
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
            if (v.length < 6) return s.passwordMinLength;
            return null;
          },
        ),
        const SizedBox(height: 16),
        Consumer<AuthProvider>(
          builder: (context, auth, _) {
            if (auth.errorMessage != null) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.error.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppTheme.error, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(auth.errorMessage!,
                          style: const TextStyle(color: AppTheme.error, fontSize: 13)),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }

  Widget _buildSignInButton(AppStrings s) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) => PrimaryButton(
        label: s.loginBtn,
        isLoading: auth.isLoading,
        onPressed: _signIn,
        icon: Icons.login,
      ),
    );
  }

  Widget _buildLanguageToggle(AppStrings s) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: TextButton.icon(
        onPressed: () => context.read<LocaleProvider>().toggleLocale(),
        icon: const Icon(Icons.language, size: 18),
        label: Text(s.switchLanguage),
        style: TextButton.styleFrom(foregroundColor: AppTheme.textSecondary),
      ),
    );
  }
}
