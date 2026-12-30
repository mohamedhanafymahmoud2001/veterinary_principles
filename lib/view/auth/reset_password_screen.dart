import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../compnanet/app_colors.dart';
import '../../compnanet/app_localizations.dart';
import '../../compnanet/auth_layout.dart';
import '../../compnanet/custom_text_field.dart';
import '../../compnanet/primary_button.dart';
import '../../prov/auth_provider.dart';
import 'login.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submitReset(BuildContext context, AuthProvider provider) async {
    if (_formKey.currentState!.validate()) {
      provider.clearError();
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      final successMsg = context.translate('snack_password_reset_success');
      bool success = await provider.resetPassword(
        _passwordController.text,
        _confirmPasswordController.text,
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
        navigator.pushNamedAndRemoveUntil('/home', (route) => false);
        navigator.push(MaterialPageRoute(builder: (_) => const Login()));
      } else {
        showAuthErrorSnackBar(
          this.context,
          provider.lastError ?? 'تعذر إعادة تعيين كلمة المرور',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return AuthLayout(
      showBackButton: true,
      showSmallLogo: true,
      brandingTitle: context.translate('branding_title_reset'),
      brandingDescription: context.translate('branding_desc_reset'),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              context.translate('enter_new_password_title'),
              style: const TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.translate('enter_new_password_desc'),
              style: const TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 14,
                color: AppColors.textGray,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 40),

            // New Password Field
            CustomTextField(
              controller: _passwordController,
              hintText: context.translate('new_password'),
              obscureText: authProvider.obscurePassword,
              prefixIcon: const Icon(Icons.lock_outline_rounded,
                  color: AppColors.primary, size: 20),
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
                  return context.translate('val_enter_new_password');
                }
                if (value.trim().length < 6) {
                  return context.translate('val_password_length');
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Confirm Password Field
            CustomTextField(
              controller: _confirmPasswordController,
              hintText: context.translate('confirm_password'),
              obscureText: authProvider.obscureConfirmPassword,
              prefixIcon: const Icon(Icons.lock_outline_rounded,
                  color: AppColors.primary, size: 20),
              suffixIcon: InkWell(
                onTap: authProvider.toggleConfirmPasswordVisibility,
                borderRadius: BorderRadius.circular(20),
                child: Icon(
                  authProvider.obscureConfirmPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.textMediumGray,
                  size: 20,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return context.translate('val_confirm_password');
                }
                if (value != _passwordController.text) {
                  return context.translate('val_passwords_dont_match');
                }
                return null;
              },
            ),
            const SizedBox(height: 60),

            AuthErrorBanner(
              errorMessage: authProvider.lastError,
              onDismiss: authProvider.clearError,
            ),

            // Submit Button
            Center(
              child: PrimaryButton(
                text: context.translate('next'),
                isLoading: authProvider.isLoading,
                onPressed: () => _submitReset(context, authProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
