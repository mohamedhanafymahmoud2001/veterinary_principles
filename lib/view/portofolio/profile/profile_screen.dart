import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/app_navbar.dart';
import '../../../compnanet/app_footer.dart';
import '../../../compnanet/animated_section.dart';
import '../../../prov/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}
class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late AnimationController _headerController;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;
  // Mock user data
  final String _userName = 'محمد أحمد';
  final String _userEmail = 'mohammed@example.com';
  final String _userPhone = '0512345678';
  final String _userType = 'مالك حيوانات أليفة';
  final String _joinDate = 'يونيو 2024';

  bool _isEditingPersonal = false;
  bool _isEditingPassword = false;

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _oldPasswordController;
  late TextEditingController _newPasswordController;
  late TextEditingController _confirmPasswordController;

  final _personalFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: _userName);
    _emailController = TextEditingController(text: _userEmail);
    _phoneController = TextEditingController(text: _userPhone);
    _oldPasswordController = TextEditingController();
    _newPasswordController = TextEditingController();
    _confirmPasswordController = TextEditingController();

    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _headerFade = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    ));

    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _headerController.forward();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _headerController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _savePersonalInfo() {
    if (_personalFormKey.currentState!.validate()) {
      setState(() => _isEditingPersonal = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تم تحديث المعلومات الشخصية بنجاح',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'TajawalM', color: AppColors.white),
          ),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  void _savePassword() {
    if (_passwordFormKey.currentState!.validate()) {
      setState(() {
        _isEditingPassword = false;
        _oldPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'تم تغيير كلمة المرور بنجاح',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'TajawalM', color: AppColors.white),
          ),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F8F8),
        body: Column(
          children: [
            const AppNavbar(currentIndex: -1),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  children: [
                    _buildPageHeader(),
                    _buildProfileContent(),
                    const AppFooter(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageHeader() {
    return SlideTransition(
      position: _headerSlide,
      child: FadeTransition(
        opacity: _headerFade,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2E0000), Color(0xFF7A0C0C)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
          ),
          child: Column(
            children: [
              // Avatar
              Stack(
                alignment: Alignment.bottomLeft,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      color: AppColors.primary,
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 54,
                      color: Colors.white,
                    ),
                  ),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          width: 1),
                    ),
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      size: 14,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                _userName,
                style: const TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _userType,
                style: TextStyle(
                  fontFamily: 'TajawalR',
                  fontSize: 13,
                  color: Colors.white.withValues(alpha: 0.75),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.calendar_today_outlined,
                      color: Colors.white54, size: 12),
                  const SizedBox(width: 4),
                  Text(
                    'عضو منذ $_joinDate',
                    style: const TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 12,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 850;
          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      _buildStatsRow(),
                      const SizedBox(height: 24),
                      _buildPersonalInfoCard(),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      _buildPasswordCard(),
                      const SizedBox(height: 24),
                      _buildAppointmentsCard(),
                    ],
                  ),
                ),
              ],
            );
          }
          return Column(
            children: [
              _buildStatsRow(),
              const SizedBox(height: 24),
              _buildPersonalInfoCard(),
              const SizedBox(height: 24),
              _buildPasswordCard(),
              const SizedBox(height: 24),
              _buildAppointmentsCard(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatsRow() {
    return AnimatedSection(
      child: Row(
        children: [
          _buildStatCard(
            icon: Icons.calendar_month_outlined,
            label: 'المواعيد',
            value: '12',
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            icon: Icons.pets_outlined,
            label: 'الحيوانات',
            value: '3',
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            icon: Icons.receipt_long_outlined,
            label: 'الفواتير',
            value: '8',
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 12,
                color: AppColors.textGray,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfoCard() {
    final authProvider = Provider.of<AuthProvider>(context);
    return AnimatedSection(
      delay: const Duration(milliseconds: 100),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'المعلومات الشخصية',
                  style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                _isEditingPersonal
                    ? Row(
                        children: [
                          TextButton(
                            onPressed: () =>
                                setState(() => _isEditingPersonal = false),
                            child: const Text(
                              'إلغاء',
                              style: TextStyle(
                                fontFamily: 'TajawalM',
                                color: AppColors.textGray,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: authProvider.isLoading
                                ? null
                                : _savePersonalInfo,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              textStyle:
                                  const TextStyle(fontFamily: 'TajawalM'),
                            ),
                            child: const Text('حفظ'),
                          ),
                        ],
                      )
                    : _buildEditButton(
                        onTap: () =>
                            setState(() => _isEditingPersonal = true)),
              ],
            ),
            const SizedBox(height: 4),
            Container(height: 1, color: const Color(0xFFF0F0F0)),
            const SizedBox(height: 20),

            if (_isEditingPersonal)
              Form(
                key: _personalFormKey,
                child: Column(
                  children: [
                    _buildEditField(
                      controller: _nameController,
                      label: 'الاسم',
                      icon: Icons.person_outline,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'يرجى إدخال الاسم' : null,
                    ),
                    const SizedBox(height: 16),
                    _buildEditField(
                      controller: _emailController,
                      label: 'البريد الإلكتروني',
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'يرجى إدخال الإيميل';
                        }
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                            .hasMatch(v)) {
                          return 'يرجى إدخال إيميل صحيح';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildEditField(
                      controller: _phoneController,
                      label: 'رقم الجوال',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: (v) => v == null || v.isEmpty
                          ? 'يرجى إدخال رقم الجوال'
                          : null,
                    ),
                  ],
                ),
              )
            else
              Column(
                children: [
                  _buildInfoRow(
                      icon: Icons.person_outline,
                      label: 'الاسم',
                      value: _nameController.text),
                  const SizedBox(height: 14),
                  _buildInfoRow(
                      icon: Icons.mail_outline_rounded,
                      label: 'الإيميل',
                      value: _emailController.text),
                  const SizedBox(height: 14),
                  _buildInfoRow(
                      icon: Icons.phone_outlined,
                      label: 'الجوال',
                      value: _phoneController.text),
                  const SizedBox(height: 14),
                  _buildInfoRow(
                      icon: Icons.badge_outlined,
                      label: 'نوع الحساب',
                      value: _userType),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Provider.of<AuthProvider>(context, listen: false).logout();
                            Navigator.of(context).pushReplacementNamed('/home');
                          },
                          icon: const Icon(Icons.logout, color: Colors.red, size: 18),
                          label: const Text(
                            'تسجيل الخروج',
                            style: TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 14,
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.red, width: 1.5),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordCard() {
    final authProvider = Provider.of<AuthProvider>(context);
    return AnimatedSection(
      delay: const Duration(milliseconds: 150),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'كلمة المرور',
                  style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                _isEditingPassword
                    ? Row(
                        children: [
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _isEditingPassword = false;
                                _oldPasswordController.clear();
                                _newPasswordController.clear();
                                _confirmPasswordController.clear();
                              });
                            },
                            child: const Text(
                              'إلغاء',
                              style: TextStyle(
                                fontFamily: 'TajawalM',
                                color: AppColors.textGray,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed:
                                authProvider.isLoading ? null : _savePassword,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              textStyle:
                                  const TextStyle(fontFamily: 'TajawalM'),
                            ),
                            child: const Text('حفظ'),
                          ),
                        ],
                      )
                    : _buildEditButton(
                        onTap: () =>
                            setState(() => _isEditingPassword = true)),
              ],
            ),
            const SizedBox(height: 4),
            Container(height: 1, color: const Color(0xFFF0F0F0)),
            const SizedBox(height: 20),

            if (_isEditingPassword)
              Form(
                key: _passwordFormKey,
                child: Column(
                  children: [
                    _buildEditField(
                      controller: _oldPasswordController,
                      label: 'كلمة المرور الحالية',
                      icon: Icons.lock_outline_rounded,
                      obscure: true,
                      validator: (v) => v == null || v.isEmpty
                          ? 'يرجى إدخال كلمة المرور الحالية'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    _buildEditField(
                      controller: _newPasswordController,
                      label: 'كلمة المرور الجديدة',
                      icon: Icons.lock_open_outlined,
                      obscure: true,
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'يرجى إدخال كلمة المرور الجديدة';
                        }
                        if (v.length < 6) {
                          return 'يجب أن تكون 6 أحرف على الأقل';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildEditField(
                      controller: _confirmPasswordController,
                      label: 'تأكيد كلمة المرور الجديدة',
                      icon: Icons.lock_reset_outlined,
                      obscure: true,
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'يرجى تأكيد كلمة المرور';
                        }
                        if (v != _newPasswordController.text) {
                          return 'كلمتا المرور غير متطابقتين';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              )
            else
              _buildInfoRow(
                icon: Icons.lock_outline_rounded,
                label: 'كلمة المرور',
                value: '••••••••',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentsCard() {
    final appointments = [
      _AppointmentData(
        title: 'فحص دوري - ريان',
        date: '١٥ يوليو ٢٠٢٤',
        status: 'قادم',
        statusColor: const Color(0xFF27AE60),
        icon: Icons.medical_services_outlined,
      ),
      _AppointmentData(
        title: 'تحليل دم - لولو',
        date: '٢ يوليو ٢٠٢٤',
        status: 'منتهي',
        statusColor: AppColors.textGray,
        icon: Icons.biotech_outlined,
      ),
      _AppointmentData(
        title: 'تطعيم سنوي - ريان',
        date: '١٠ يونيو ٢٠٢٤',
        status: 'منتهي',
        statusColor: AppColors.textGray,
        icon: Icons.vaccines_outlined,
      ),
    ];

    return AnimatedSection(
      delay: const Duration(milliseconds: 200),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'آخر المواعيد',
                  style: TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).pushNamed('/contact'),
                  child: const Text(
                    'احجز موعد',
                    style: TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 13,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            Container(height: 1, color: const Color(0xFFF0F0F0)),
            const SizedBox(height: 16),
            ...appointments.map((apt) => _buildAppointmentItem(apt)),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentItem(_AppointmentData data) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(data.icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: const TextStyle(
                    fontFamily: 'TajawalM',
                    fontSize: 13,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  data.date,
                  style: const TextStyle(
                    fontFamily: 'TajawalR',
                    fontSize: 11,
                    color: AppColors.textGray,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: data.statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              data.status,
              style: TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 11,
                color: data.statusColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.07),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppColors.primary, size: 17),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 11,
                color: AppColors.textGray,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 14,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEditField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscure = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontFamily: 'TajawalM', fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontFamily: 'TajawalR',
          fontSize: 13,
          color: AppColors.textGray,
        ),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 18),
        filled: true,
        fillColor: const Color(0xFFF7F7F8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
              color: AppColors.primary.withValues(alpha: 0.1), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _buildEditButton({required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.edit_outlined, size: 14, color: AppColors.primary),
            SizedBox(width: 5),
            Text(
              'تعديل',
              style: TextStyle(
                fontFamily: 'TajawalM',
                fontSize: 12,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentData {
  final String title;
  final String date;
  final String status;
  final Color statusColor;
  final IconData icon;

  _AppointmentData({
    required this.title,
    required this.date,
    required this.status,
    required this.statusColor,
    required this.icon,
  });
}
