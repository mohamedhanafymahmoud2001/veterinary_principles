import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../compnanet/app_colors.dart';
import '../../compnanet/app_localizations.dart';
import '../../compnanet/auth_layout.dart';
import '../../compnanet/otp_input_fields.dart';
import '../../compnanet/primary_button.dart';
import '../../prov/auth_provider.dart';
import 'reset_password_screen.dart';

class OtpScreen extends StatefulWidget {
  final String email;

  const OtpScreen({super.key, required this.email});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  String _otpCode = '';

  void _submitOtp(BuildContext context, AuthProvider provider) async {
    if (_otpCode.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.translate('val_enter_complete_otp'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'TajawalM'),
          ),
          backgroundColor: AppColors.red,
        ),
      );
      return;
    }

    final navigator = Navigator.of(context);
    bool success = await provider.verifyOtp(_otpCode);
    if (success && mounted) {
      navigator.push(
        MaterialPageRoute(
          builder: (_) => const ResetPasswordScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return AuthLayout(
      showBackButton: true,
      showSmallLogo: true,
      brandingTitle: context.translate('branding_title_otp'),
      brandingDescription: context.translate('branding_desc_otp'),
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
            context.translate('otp_desc'),
            style: const TextStyle(
              fontFamily: 'TajawalR',
              fontSize: 14,
              color: AppColors.textGray,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 40),

          // OTP Fields
          OtpInputFields(
            length: 6,
            onChanged: (code) {
              setState(() {
                _otpCode = code;
              });
            },
          ),
          const SizedBox(height: 16),

          // Resend code
          Center(
            child: TextButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                await authProvider.sendOtp(widget.email);
                if (mounted) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        context.translate('snack_otp_resent'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontFamily: 'TajawalM'),
                      ),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                }
              },
              child: Text(
                context.translate('resend_code'),
                style: const TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 13,
                  color: AppColors.textMediumGray,
                ),
              ),
            ),
          ),
          const SizedBox(height: 48),

          // Submit Button
          Center(
            child: PrimaryButton(
              text: context.translate('next'),
              isLoading: authProvider.isLoading,
              onPressed: () => _submitOtp(context, authProvider),
            ),
          ),
        ],
      ),
    );
  }
}
