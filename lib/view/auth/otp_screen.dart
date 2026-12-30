import 'dart:async';
import 'package:flutter/foundation.dart';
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
  int _resendCooldown = 0;
  int _otpFieldEpoch = 0;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _startCooldown();
    });
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _resendCooldown = 30);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCooldown <= 1) {
        timer.cancel();
        setState(() => _resendCooldown = 0);
      } else {
        setState(() => _resendCooldown--);
      }
    });
  }

  void _submitOtp(BuildContext context, AuthProvider provider) async {
    if (_otpCode.length < 6) {
      showAuthErrorSnackBar(context, context.translate('val_enter_complete_otp'));
      return;
    }

    provider.clearError();
    final navigator = Navigator.of(context);
    bool success = await provider.verifyOtp(_otpCode);
    if (!mounted) return;
    if (success) {
      navigator.push(
        MaterialPageRoute(
          builder: (_) => const ResetPasswordScreen(),
        ),
      );
    } else {
      showAuthErrorSnackBar(
        this.context,
        provider.lastError ?? context.translate('val_enter_complete_otp'),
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
            key: ValueKey(_otpFieldEpoch),
            length: 6,
            onChanged: (code) {
              setState(() {
                _otpCode = code;
              });
            },
          ),
          if (kDebugMode && (authProvider.debugOtpCode ?? '').isNotEmpty) ...[
            const SizedBox(height: 12),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                ),
                child: Text(
                  'رمز التحقق المرسل (${widget.email}): ${authProvider.debugOtpCode}',
                  style: const TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 12,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),

          // Resend code
          Center(
            child: TextButton(
              onPressed: (_resendCooldown > 0 || authProvider.isLoading)
                  ? null
                  : () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final sentMsg = context.translate('snack_otp_resent');
                      final ok = await authProvider.sendOtp(widget.email);
                      if (!mounted) return;
                      if (ok) {
                        setState(() {
                          _otpCode = '';
                          _otpFieldEpoch++;
                        });
                        _startCooldown();
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              sentMsg,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontFamily: 'TajawalM'),
                            ),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      } else {
                        showAuthErrorSnackBar(
                          this.context,
                          authProvider.lastError ?? 'تعذر إعادة إرسال الرمز',
                        );
                      }
                    },
              child: Text(
                _resendCooldown > 0
                    ? '${context.translate('resend_code')} ($_resendCooldown)'
                    : context.translate('resend_code'),
                style: TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 13,
                  color: _resendCooldown > 0
                      ? AppColors.textGray
                      : AppColors.textMediumGray,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          AuthErrorBanner(
            errorMessage: authProvider.lastError,
            onDismiss: authProvider.clearError,
          ),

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
