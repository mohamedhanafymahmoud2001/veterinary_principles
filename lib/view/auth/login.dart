import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../compnanet/app_colors.dart';
import '../../compnanet/app_localizations.dart';
import '../../compnanet/auth_layout.dart';
import '../../compnanet/custom_text_field.dart';
import '../../compnanet/primary_button.dart';
import '../../prov/auth_provider.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitLogin(BuildContext context, AuthProvider provider) async {
    if (_formKey.currentState!.validate()) {
      provider.clearError();
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      final successMsg = context.translate('snack_login_success');
      bool success = await provider.login(
        _emailController.text.trim(),
        _passwordController.text,
      );
      if (!mounted) return;
      if (success) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              successMsg,
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'TajawalM'),
            ),
            backgroundColor: AppColors.primary,
          ),
        );
        navigator.pushReplacementNamed('/erp');
      } else {
        showAuthErrorSnackBar(
          this.context,
          provider.lastError ?? 'تعذر تسجيل الدخول، يرجى التحقق من البيانات',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return AuthLayout(
      showBackButton: false, // Root screen
      showSmallLogo: true,
      brandingTitle: context.translate('branding_title_login'),
      brandingDescription: context.translate('branding_desc_login'),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Text
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  context.translate('welcome_title'),
                  style: const TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const Text(
                  '👋',
                  style: TextStyle(fontSize: 28),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Subtitle
            Text(
              context.translate('welcome_subtitle_login'),
              style: const TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 14,
                color: AppColors.textGray,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 36),
            
            // Email Field
            CustomTextField(
              controller: _emailController,
              hintText: context.translate('email'),
              keyboardType: TextInputType.emailAddress,
              prefixIcon: const Icon(
                Icons.mail_outline_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              validator: (value) {
                final clean = value?.trim() ?? '';
                if (clean.isEmpty) {
                  return context.translate('val_enter_email');
                }
                if (!RegExp(r'^[\w.+\-]+@([\w\-]+\.)+[\w\-]{2,}$').hasMatch(clean)) {
                  return context.translate('val_valid_email');
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Password Field
            CustomTextField(
              controller: _passwordController,
              hintText: context.translate('password'),
              obscureText: authProvider.obscurePassword,
              prefixIcon: const Icon(
                Icons.lock_outline_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              suffixIcon: InkWell(
                onTap: authProvider.togglePasswordVisibility,
                borderRadius: BorderRadius.circular(20),
                child: Icon(
                  authProvider.obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.textMediumGray,
                  size: 20,
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return context.translate('val_enter_password');
                }
                if (value.trim().length < 6) {
                  return context.translate('val_password_length');
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            
            // Forgot Password link
            Align(
              alignment: Alignment.center,
              child: TextButton(
                onPressed: () {
                  authProvider.clearError();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ForgotPasswordScreen(),
                    ),
                  );
                },
                child: Text(
                  context.translate('forgot_password_q'),
                  style: const TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 14,
                    color: AppColors.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Don't have an account link
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                runSpacing: 4,
                children: [
                  Text(
                    context.translate('dont_have_account'),
                    style: const TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 14,
                      color: AppColors.textGray,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      authProvider.resetRegisterFields();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: Text(
                      context.translate('create_account_btn'),
                      style: const TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 14,
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            
            AuthErrorBanner(
              errorMessage: authProvider.lastError,
              onDismiss: authProvider.clearError,
            ),

            // Login Button
            Center(
              child: PrimaryButton(
                text: context.translate('login_btn'),
                isLoading: authProvider.isLoading,
                onPressed: () => _submitLogin(context, authProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
