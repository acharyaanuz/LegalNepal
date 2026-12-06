import 'package:flutter/material.dart';
import 'widgets/app_notifier_builder.dart';
import 'theme.dart';
import 'widgets/common_widgets.dart';
import 'services/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String _role = 'client';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() => _obscurePassword = !_obscurePassword);
  }

  void _switchRole(String role) {
    setState(() => _role = role);
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = AuthProvider.instance;
    final success = await auth.login(
      _emailController.text.trim(),
      _passwordController.text,
      _role,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pushReplacementNamed(
          context, _role == 'client' ? '/home' : '/lawyer-home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.error ?? 'Login failed'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppGradients.heroGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.textWhite.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.textWhite.withValues(alpha: 0.3),
                            width: 2),
                      ),
                      child: const Icon(Icons.balance,
                          size: 56, color: AppColors.textWhite),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Welcome Back',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: AppColors.textWhite,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Sign in to continue to LegalNepal',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.textWhite.withValues(alpha: 0.8),
                          ),
                    ),
                    const SizedBox(height: 32),
                    // Card form
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: AppDecorations.glassCard,
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Role selector
                            Text(
                              'I am a',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: AppColors.textMedium,
                                  ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _RoleChip(
                                    label: 'Client',
                                    icon: Icons.person,
                                    selected: _role == 'client',
                                    onTap: () => _switchRole('client'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _RoleChip(
                                    label: 'Lawyer',
                                    icon: Icons.gavel,
                                    selected: _role == 'lawyer',
                                    onTap: () => _switchRole('lawyer'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            // Email/Phone
                            AppTextField(
                              controller: _emailController,
                              label: 'Email or Phone',
                              hint: 'Enter your email or phone',
                              prefixIcon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter email or phone';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            // Password
                            AppTextField(
                              controller: _passwordController,
                              label: 'Password',
                              hint: 'Enter your password',
                              prefixIcon: Icons.lock_outline,
                              obscureText: _obscurePassword,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: AppColors.textLight,
                                ),
                                onPressed: _togglePasswordVisibility,
                              ),
                              validator: (value) {
                                if (value == null || value.length < 6) {
                                  return 'Password must be at least 6 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 8),
                            // Forgot password
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Password reset is not configured. Please contact the app administrator.')),
                                  );
                                },
                                child: const Text('Forgot Password?',
                                    style: TextStyle(color: AppColors.primary)),
                              ),
                            ),
                            const SizedBox(height: 24),
                            // Login button
                            AppNotifierBuilder<AuthProvider>(
                              notifier: AuthProvider.instance,
                              builder: (context, auth) {
                                return AppPrimaryButton(
                                  label: 'Sign In',
                                  onPressed: _login,
                                  isLoading: auth.isLoading,
                                  fullWidth: true,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Register link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account?",
                          style: TextStyle(
                              color:
                                  AppColors.textWhite.withValues(alpha: 0.8)),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/register'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.textWhite,
                            padding: EdgeInsets.zero,
                          ),
                          child: const Text(
                            'Create Account',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.textWhite,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RoleChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.textWhite
              : AppColors.textWhite.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : AppColors.textWhite.withValues(alpha: 0.5),
            width: selected ? 2 : 1.5,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          children: [
            Icon(icon,
                size: 24,
                color: selected ? AppColors.primary : AppColors.textWhite),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.primary : AppColors.textWhite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
