import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'ar': {
      // Branding Layouts
      'branding_title_login': 'مختبر بيطري متكامل',
      'branding_desc_login': 'نتائج دقيقة وسريعة تساعد في التشخيص واتخاذ القرار العلاجي المناسب',
      'branding_title_register': 'تشخيص أدق... رعاية أفضل',
      'branding_desc_register': 'فحوصات وتحاليل متقدمة لدعم صحة حيوانك',
      'branding_title_forgot': 'رعاية بيطرية احترافية',
      'branding_desc_forgot': 'فريق متخصص يقدم أفضل خدمات الفحص والعلاج لحيوانك',
      'branding_title_otp': 'صيدلية بيطرية موثوقة',
      'branding_desc_otp': 'جميع الأدوية والمستلزمات البيطرية في مكان واحد',
      'branding_title_reset': 'إدارة سهلة للمواعيد',
      'branding_desc_reset': 'احجز وتابع مواعيد الزيارات والفحوصات بكل سهولة',

      // General / Auth Screens
      'welcome_title': 'حي الله من جانا',
      'welcome_subtitle_login': 'سجّل دخولك لاستعراض خدماتنا المتكاملة\nمختبر - معمل - صيدلية',
      'welcome_subtitle_register': 'سجّل حساب جديد لاستعراض خدماتنا المتكاملة\nمختبر - معمل - صيدلية',
      'email': 'الإيميل',
      'password': 'كلمة المرور',
      'new_password': 'كلمة المرور الجديدة',
      'confirm_password': 'تأكيد كلمة المرور',
      'forgot_password_q': 'هل نسيت كلمة المرور؟',
      'dont_have_account': 'ليس لديك حساب ؟! ',
      'create_account_btn': 'إنشاء حساب جديد',
      'login_btn': 'تسجيل الدخول',
      'register_btn': 'إنشاء حساب',
      'next': 'التالي',
      'name': 'الإسم',
      'gender': 'النوع',
      'male': 'ذكر',
      'female': 'أنثى',
      'birth_date': 'تاريخ الميلاد',
      'phone_number': 'رقم الجوال',
      'already_have_account': 'لديك حساب بالفعل؟! ',
      
      // Forgot Password & Reset & OTP
      'reset_password_title': 'إعادة تعيين كلمة المرور',
      'reset_password_desc': 'أدخل البيانات المطلوبة لإعادة تعيين كلمة المرور',
      'enter_new_password_title': 'أدخل كلمة المرور الجديدة',
      'enter_new_password_desc': 'أدخل كلمة مرور متاحة',
      'otp_desc': 'أدخل رقم تأكيد الحساب المرسل عبر الإيميل',
      'resend_code': 'إعادة إرسال الرمز',

      // Validations
      'val_enter_email': 'يرجى إدخال البريد الإلكتروني',
      'val_valid_email': 'يرجى إدخال بريد إلكتروني صحيح',
      'val_enter_password': 'يرجى إدخال كلمة المرور',
      'val_password_length': 'يجب أن تكون كلمة المرور 6 أحرف على الأقل',
      'val_enter_name': 'يرجى إدخال الاسم',
      'val_select_gender': 'يرجى اختيار النوع',
      'val_select_birthdate': 'يرجى اختيار تاريخ الميلاد',
      'val_enter_phone': 'يرجى إدخال رقم الجوال',
      'val_enter_new_password': 'يرجى إدخال كلمة المرور الجديدة',
      'val_confirm_password': 'يرجى تأكيد كلمة المرور',
      'val_passwords_dont_match': 'كلمتا المرور غير متطابقتين',
      'val_enter_complete_otp': 'يرجى إدخال رمز التحقق كاملاً',

      // Snackbars
      'snack_login_success': 'تم تسجيل الدخول بنجاح!',
      'snack_register_success': 'تم إنشاء الحساب بنجاح!',
      'snack_otp_resent': 'تم إرسال رمز التحقق من جديد',
      'snack_password_reset_success': 'تم تغيير كلمة المرور بنجاح!',

      // Navbar & Footer
      'nav_home': 'الرئيسية',
      'nav_about': 'تعرف علينا',
      'nav_services': 'الخدمات',
      'nav_blog': 'مقالات طبية',
      'nav_contact': 'اتصل بنا',
      'nav_book_now': 'احجز موعد',
      'nav_login': 'تسجيل دخول',
      'nav_erp_panel': 'نظام ERP',
      'footer_tagline': 'نقدم خدمات بيطرية متكاملة وعالية الجودة\nلحيوانات المزرعة والحيوانات الأليفة.',
      'footer_quick_links': 'روابط سريعة',
      'footer_policies': 'السياسات والشروط',
      'footer_privacy': 'سياسة الخصوصية',
      'footer_terms': 'سياسة وشروط الاستخدام',
    },
    'en': {
      // Branding Layouts
      'branding_title_login': 'Integrated Vet Lab',
      'branding_desc_login': 'Accurate and fast results assisting in diagnosis and treatment plans',
      'branding_title_register': 'Accurate Diagnosis... Better Care',
      'branding_desc_register': 'Advanced tests and diagnostics to support your pet\'s health',
      'branding_title_forgot': 'Professional Vet Care',
      'branding_desc_forgot': 'Specialized team providing premium diagnostics and treatment',
      'branding_title_otp': 'Trusted Vet Pharmacy',
      'branding_desc_otp': 'All veterinary medications and supplies in one place',
      'branding_title_reset': 'Easy Appointment Booking',
      'branding_desc_reset': 'Book and manage clinic visits and examinations effortlessly',

      // General / Auth Screens
      'welcome_title': 'Welcome!',
      'welcome_subtitle_login': 'Log in to explore our comprehensive services\nLab - Clinic - Pharmacy',
      'welcome_subtitle_register': 'Create a new account to explore our services\nLab - Clinic - Pharmacy',
      'email': 'Email',
      'password': 'Password',
      'new_password': 'New Password',
      'confirm_password': 'Confirm Password',
      'forgot_password_q': 'Forgot your password?',
      'dont_have_account': 'Don\'t have an account? ',
      'create_account_btn': 'Create a new account',
      'login_btn': 'Log In',
      'register_btn': 'Register',
      'next': 'Next',
      'name': 'Name',
      'gender': 'Gender',
      'male': 'Male',
      'female': 'Female',
      'birth_date': 'Birth Date',
      'phone_number': 'Phone Number',
      'already_have_account': 'Already have an account? ',
      
      // Forgot Password & Reset & OTP
      'reset_password_title': 'Reset Password',
      'reset_password_desc': 'Enter the required details to reset your password',
      'enter_new_password_title': 'Enter New Password',
      'enter_new_password_desc': 'Choose a secure new password',
      'otp_desc': 'Enter the confirmation code sent to your email',
      'resend_code': 'Resend Code',

      // Validations
      'val_enter_email': 'Please enter your email',
      'val_valid_email': 'Please enter a valid email address',
      'val_enter_password': 'Please enter your password',
      'val_password_length': 'Password must be at least 6 characters long',
      'val_enter_name': 'Please enter your name',
      'val_select_gender': 'Please select gender',
      'val_select_birthdate': 'Please select your birth date',
      'val_enter_phone': 'Please enter your phone number',
      'val_enter_new_password': 'Please enter your new password',
      'val_confirm_password': 'Please confirm your password',
      'val_passwords_dont_match': 'Passwords do not match',
      'val_enter_complete_otp': 'Please enter the complete verification code',

      // Snackbars
      'snack_login_success': 'Logged in successfully!',
      'snack_register_success': 'Account created successfully!',
      'snack_otp_resent': 'Verification code resent successfully',
      'snack_password_reset_success': 'Password reset completed!',

      // Navbar & Footer
      'nav_home': 'Home',
      'nav_about': 'About Us',
      'nav_services': 'Services',
      'nav_blog': 'Medical Articles',
      'nav_contact': 'Contact Us',
      'nav_book_now': 'Book Appointment',
      'nav_login': 'Sign In',
      'nav_erp_panel': 'ERP System',
      'footer_tagline': 'Integrated, high-quality veterinary services\nfor farm animals and pets.',
      'footer_quick_links': 'Quick Links',
      'footer_policies': 'Policies & Terms',
      'footer_privacy': 'Privacy Policy',
      'footer_terms': 'Terms of Use',
    }
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['ar', 'en'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(LocalizationsDelegate<AppLocalizations> old) => false;
}

extension LocalizationExtension on BuildContext {
  String translate(String key) => AppLocalizations.of(this)?.translate(key) ?? key;
}
