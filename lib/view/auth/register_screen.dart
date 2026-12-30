import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../compnanet/app_colors.dart';
import '../../compnanet/app_localizations.dart';
import '../../compnanet/auth_layout.dart';
import '../../compnanet/custom_text_field.dart';
import '../../compnanet/custom_dropdown.dart';
import '../../compnanet/custom_date_picker.dart';
import '../../compnanet/primary_button.dart';
import '../../prov/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitRegister(BuildContext context, AuthProvider provider) async {
    if (_formKey.currentState!.validate()) {
      provider.clearError();
      final messenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);
      final successMsg = context.translate('snack_register_success');
      bool success = await provider.register(
        name: _nameController.text.trim(),
        type: provider.selectedType ?? '',
        birthDate: provider.selectedBirthDate,
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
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
      } else {
        showAuthErrorSnackBar(
          this.context,
          provider.lastError ?? 'تعذر إنشاء الحساب، يرجى مراجعة البيانات',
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
      brandingTitle: context.translate('branding_title_register'),
      brandingDescription: context.translate('branding_desc_register'),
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
                const Text('👋', style: TextStyle(fontSize: 28)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              context.translate('welcome_subtitle_register'),
              style: const TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 14,
                color: AppColors.textGray,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),

            // Name Field
            CustomTextField(
              controller: _nameController,
              hintText: context.translate('name'),
              keyboardType: TextInputType.name,
              prefixIcon: const Icon(Icons.person_outline_rounded,
                  color: AppColors.primary, size: 20),
              validator: (value) {
                if (value == null || value.trim().length < 2) return context.translate('val_enter_name');
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Type Dropdown
            CustomDropdown<String>(
              value: authProvider.selectedType,
              hintText: context.translate('gender'),
              onChanged: (val) =>
                  Provider.of<AuthProvider>(context, listen: false)
                      .setSelectedType(val),
              validator: (value) {
                if (value == null || value.isEmpty) return context.translate('val_select_gender');
                return null;
              },
              items: [
                DropdownMenuItem(
                  value: 'ذكر',
                  child: Text(
                    context.translate('male'),
                    style: const TextStyle(fontFamily: 'TajawalR'),
                  ),
                ),
                DropdownMenuItem(
                  value: 'أنثى',
                  child: Text(
                    context.translate('female'),
                    style: const TextStyle(fontFamily: 'TajawalR'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Birthdate Picker
            CustomDatePicker(
              selectedDate: authProvider.selectedBirthDate,
              hintText: context.translate('birth_date'),
              onDateSelected: (date) =>
                  Provider.of<AuthProvider>(context, listen: false)
                      .setSelectedBirthDate(date),
              validator: (value) {
                if (value == null || value.isEmpty) return context.translate('val_select_birthdate');
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Email Field
            CustomTextField(
              controller: _emailController,
              hintText: context.translate('email'),
              keyboardType: TextInputType.emailAddress,
              prefixIcon: const Icon(Icons.mail_outline_rounded,
                  color: AppColors.primary, size: 20),
              validator: (value) {
                final clean = value?.trim() ?? '';
                if (clean.isEmpty) return context.translate('val_enter_email');
                if (!RegExp(r'^[\w.+\-]+@([\w\-]+\.)+[\w\-]{2,}$').hasMatch(clean)) {
                  return context.translate('val_valid_email');
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Phone Field
            CustomTextField(
              controller: _phoneController,
              hintText: context.translate('phone_number'),
              keyboardType: TextInputType.phone,
              prefixIcon: const Icon(Icons.phone_outlined,
                  color: AppColors.primary, size: 20),
              validator: (value) {
                final clean = value?.trim() ?? '';
                if (clean.isEmpty || !RegExp(r'^[0-9+\-\s]{7,20}$').hasMatch(clean)) {
                  return context.translate('val_enter_phone');
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Password Field
            CustomTextField(
              controller: _passwordController,
              hintText: context.translate('password'),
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
                if (value == null || value.trim().isEmpty) return context.translate('val_enter_password');
                if (value.trim().length < 6) return context.translate('val_password_length');
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Already have account link
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                runSpacing: 4,
                children: [
                  Text(
                    context.translate('already_have_account'),
                    style: const TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 14,
                      color: AppColors.textGray,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      authProvider.clearError();
                      Navigator.pop(context);
                    },
                    child: Text(
                      context.translate('login_btn'),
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
            const SizedBox(height: 32),

            AuthErrorBanner(
              errorMessage: authProvider.lastError,
              onDismiss: authProvider.clearError,
            ),

            // Register Button
            Center(
              child: PrimaryButton(
                text: context.translate('register_btn'),
                isLoading: authProvider.isLoading,
                onPressed: () => _submitRegister(context, authProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
