import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../compnanet/app_colors.dart';
import '../../compnanet/app_localizations.dart';
import '../../compnanet/auth_layout.dart';
import '../../compnanet/custom_text_field.dart';
import '../../compnanet/primary_button.dart';
import '../../prov/auth_provider.dart';
import 'otp_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submitForgotPassword(BuildContext context, AuthProvider provider) async {
    if (_formKey.currentState!.validate()) {
      provider.clearError();
      final navigator = Navigator.of(context);
      final email = _emailController.text.trim();
      bool success = await provider.sendOtp(email);
      if (!mounted) return;
      if (success) {
        navigator.push(
          MaterialPageRoute(
            builder: (_) => OtpScreen(email: email),
          ),
        );
      } else {
        showAuthErrorSnackBar(
          this.context,
          provider.lastError ?? 'تعذر إرسال رمز التحقق',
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
      brandingTitle: context.translate('branding_title_forgot'),
      brandingDescription: context.translate('branding_desc_forgot'),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              context.translate('reset_password_title'),
              style: const TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.translate('reset_password_desc'),
              style: const TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 14,
                color: AppColors.textGray,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 40),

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
                onPressed: () => _submitForgotPassword(context, authProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
