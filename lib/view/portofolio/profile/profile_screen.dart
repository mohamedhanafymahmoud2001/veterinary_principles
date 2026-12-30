import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../compnanet/app_navbar.dart';
import '../../../compnanet/app_footer.dart';
import '../../../compnanet/animated_section.dart';
import '../../../models/lab_models.dart';
import '../../../prov/auth_provider.dart';
import '../../../prov/lab_provider.dart';
import '../../../prov/veterinary_provider.dart';
import '../../../services/lab_export_service.dart';
import '../../erp/erp_shared_widgets.dart' show normalizeAsciiDigits;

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
  Timer? _headerTimer;

  final String _joinDate = 'يونيو 2024';

  bool _isEditingPersonal = false;
  bool _isEditingPassword = false;
  int _portalTabIndex = 0; // 0: حجوزاتي، 1: فواتيري، 2: نتائج المختبر، 3: حيواناتي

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
    final auth = context.read<AuthProvider>();
    _nameController = TextEditingController(text: auth.currentUserName);
    _emailController = TextEditingController(text: auth.currentUserEmail);
    _phoneController = TextEditingController(text: auth.currentUserPhone);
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

    _headerTimer = Timer(const Duration(milliseconds: 100), () {
      if (mounted) _headerController.forward();
    });
  }

  @override
  void dispose() {
    _headerTimer?.cancel();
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

  Future<void> _savePersonalInfo() async {
    if (!_personalFormKey.currentState!.validate()) return;
    final authProvider = context.read<AuthProvider>();
    final ok = await authProvider.updateProfile(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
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
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authProvider.lastError ?? 'تعذر تحديث المعلومات الشخصية',
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'TajawalM', color: AppColors.white),
          ),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  Future<void> _savePassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;
    final authProvider = context.read<AuthProvider>();
    final ok = await authProvider.changePassword(
      currentPassword: _oldPasswordController.text,
      newPassword: _newPasswordController.text,
      confirmPassword: _confirmPasswordController.text,
    );
    if (!mounted) return;
    if (ok) {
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
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authProvider.lastError ?? 'تعذر تغيير كلمة المرور',
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'TajawalM', color: AppColors.white),
          ),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'تم تفعيل الصورة الرمزية الافتراضية للحساب',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontFamily: 'TajawalM', color: AppColors.white),
                          ),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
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
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Builder(builder: (context) {
                final auth = context.watch<AuthProvider>();
                return Column(
                  children: [
                    Text(
                      auth.currentUserName,
                      style: const TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${auth.currentUserRole} — ${auth.currentUserBranch}',
                      style: TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                );
              }),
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
    final vetProv = context.watch<VeterinaryProvider>();
    final auth = context.watch<AuthProvider>();
    final userName = auth.currentUserName.trim();
    final userPhone = auth.currentUserPhone.trim();
    bool matchesUser(String name, String phone) =>
        (userName.isNotEmpty && name.trim() == userName) ||
        (userPhone.isNotEmpty && phone.trim() == userPhone);
    final matchedReservations = vetProv.reservationsVisitsList
        .where((r) => matchesUser(
              (r['customerName'] ?? r['client'] ?? r['clientName'] ?? '').toString(),
              (r['phone'] ?? '').toString(),
            ))
        .toList();
    final matchedInvoices = vetProv.invoicesList
        .where((inv) => matchesUser(
              (inv['clientName'] ?? inv['client'] ?? '').toString(),
              (inv['phone'] ?? '').toString(),
            ))
        .toList();
    final matchedClient = vetProv.clientsList.cast<Map<String, dynamic>?>().firstWhere(
          (c) => c != null && matchesUser((c['name'] ?? '').toString(), (c['phone'] ?? '').toString()),
          orElse: () => null,
        );
    final int animalsCount = matchedClient != null
        ? ((matchedClient['animals'] as List?) ?? const [])
            .whereType<Map>()
            .fold<int>(0, (s, a) => s + ((a['headCount'] as num?)?.toInt() ?? 1).clamp(1, 100000))
        : 0;
    final int resCount = matchedReservations.length;
    final int invCount = matchedInvoices.length;

    return AnimatedSection(
      child: Row(
        children: [
          _buildStatCard(
            icon: Icons.calendar_month_outlined,
            label: 'المواعيد',
            value: '$resCount',
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            icon: Icons.pets_outlined,
            label: 'الحيوانات',
            value: '$animalsCount',
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            icon: Icons.receipt_long_outlined,
            label: 'الفواتير',
            value: '$invCount',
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
                            onPressed: () {
                              final auth = context.read<AuthProvider>();
                              auth.clearError();
                              _nameController.text = auth.currentUserName;
                              _emailController.text = auth.currentUserEmail;
                              _phoneController.text = auth.currentUserPhone;
                              setState(() => _isEditingPersonal = false);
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
              Builder(builder: (context) {
                final auth = context.watch<AuthProvider>();
                return Column(
                  children: [
                    _buildInfoRow(
                        icon: Icons.person_outline,
                        label: 'الاسم',
                        value: auth.currentUserName),
                    const SizedBox(height: 14),
                    _buildInfoRow(
                        icon: Icons.mail_outline_rounded,
                        label: 'الإيميل',
                        value: auth.currentUserEmail),
                    const SizedBox(height: 14),
                    _buildInfoRow(
                        icon: Icons.phone_outlined,
                        label: 'الجوال',
                        value: auth.currentUserPhone),
                    const SizedBox(height: 14),
                    _buildInfoRow(
                        icon: Icons.badge_outlined,
                        label: 'نوع الحساب',
                        value: auth.currentUserRole),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Provider.of<AuthProvider>(context, listen: false)
                                  .logout();
                              Navigator.of(context).pushNamedAndRemoveUntil(
                                '/home',
                                (route) => false,
                              );
                            },
                            icon: const Icon(Icons.logout,
                                color: Colors.red, size: 18),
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
                );
              }),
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
                              authProvider.clearError();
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
    final auth = context.watch<AuthProvider>();
    final vetProv = context.watch<VeterinaryProvider>();
    LabProvider? labProv;
    try {
      labProv = context.watch<LabProvider>();
    } on ProviderNotFoundException {
      labProv = null;
    }

    final userName = auth.currentUserName.trim();
    final userPhone = auth.currentUserPhone.trim();
    bool matchesUser(String name, String phone) =>
        (userName.isNotEmpty && name.trim() == userName) ||
        (userPhone.isNotEmpty && phone.trim() == userPhone);

    final matchedReservations = vetProv.reservationsVisitsList.where((r) {
      final rName = (r['customerName'] ?? r['client'] ?? r['clientName'] ?? '').toString();
      final rPhone = (r['phone'] ?? '').toString();
      return matchesUser(rName, rPhone);
    }).toList();

    final matchedInvoices = vetProv.invoicesList.where((inv) {
      final iName = (inv['clientName'] ?? inv['client'] ?? '').toString();
      final iPhone = (inv['phone'] ?? '').toString();
      return matchesUser(iName, iPhone);
    }).toList();

    String normalizedPhone(String value) {
      final digits = normalizeAsciiDigits(value).replaceAll(RegExp(r'\D'), '');
      if (digits.startsWith('966') && digits.length == 12) return '0${digits.substring(3)}';
      if (digits.startsWith('00966') && digits.length == 14) return '0${digits.substring(5)}';
      return digits;
    }
    final portalPhone = normalizedPhone(userPhone);
    bool ownsLabInvoice(String phone) => portalPhone.isNotEmpty && normalizedPhone(phone) == portalPhone;

    final matchedLabOrders = <LabSampleOrder>[];
    if (labProv != null) {
      final matchedLabInvIds = labProv.invoices
          .where((linv) => linv.paymentStatus != 'ملغاة' && ownsLabInvoice(linv.customerPhone))
          .map((linv) => linv.invoiceId)
          .toSet();
      final vetInvIds = vetProv.invoicesList.where((inv) => ownsLabInvoice((inv['phone'] ?? '').toString()) && inv['paymentStatus'] != 'ملغاة')
          .map((inv) => inv['id']?.toString() ?? '').toSet();
      final allInvIds = {...matchedLabInvIds, ...vetInvIds};
      for (final o in labProv.orders) {
        final centralInvoice = vetProv.findInvoiceById(o.invoiceId);
        final ownerVerified = centralInvoice == null ? allInvIds.contains(o.invoiceId) : vetInvIds.contains(o.invoiceId);
        if (ownerVerified && !o.isIntakePlaceholder && !o.simulatedResults) {
          matchedLabOrders.add(o);
        }
      }
    }

    final matchedClient = vetProv.clientsList.cast<Map<String, dynamic>?>().firstWhere(
          (c) => c != null && matchesUser((c['name'] ?? '').toString(), (c['phone'] ?? '').toString()),
          orElse: () => null,
        );
    final matchedAnimals = ((matchedClient?['animals'] as List?) ?? const [])
        .whereType<Map>()
        .map((a) => Map<String, dynamic>.from(a))
        .toList();

    Widget buildTabChip(int idx, String label, int count) {
      final selected = _portalTabIndex == idx;
      return ChoiceChip(
        label: Text(
          '$label ($count)',
          style: TextStyle(
            fontFamily: 'TajawalM',
            fontSize: 12,
            color: selected ? Colors.white : AppColors.textDark,
          ),
        ),
        selected: selected,
        selectedColor: AppColors.primary,
        backgroundColor: const Color(0xFFF3F4F6),
        onSelected: (_) => setState(() => _portalTabIndex = idx),
      );
    }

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
                  'بوابة متابعة العميل',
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
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                buildTabChip(0, 'حجوزاتي', matchedReservations.length),
                buildTabChip(1, 'فواتيري', matchedInvoices.length),
                buildTabChip(2, 'نتائج المختبر', matchedLabOrders.length),
                buildTabChip(3, 'حيواناتي', matchedAnimals.length),
              ],
            ),
            const SizedBox(height: 14),
            Container(height: 1, color: const Color(0xFFF0F0F0)),
            const SizedBox(height: 16),
            if (_portalTabIndex == 0) ...[
              if (matchedReservations.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      'لا توجد مواعيد مسجلة حتى الآن',
                      style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                    ),
                  ),
                )
              else
                ...matchedReservations.take(8).map((r) {
                  final status = (r['status'] ?? 'معلق').toString();
                  final isDone = status == 'مكتمل' || status == 'تم الحضور';
                  final isCancelled = status == 'ملغي' || status == 'ملغاة';
                  final canCancel = !isDone && !isCancelled;
                  final branch = (r['branch'] ?? '').toString();
                  final time = (r['time'] ?? '').toString();
                  final subMeta = [
                    '#${r['id']}',
                    if ((r['date'] ?? '').toString().isNotEmpty) r['date'].toString(),
                    if (time.isNotEmpty) time,
                    if (branch.isNotEmpty) branch,
                  ].join(' • ');
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAppointmentItem(
                          _AppointmentData(
                            title: '${r['service'] ?? 'زيارة بيطرية'} - ${r['animalName'] ?? r['animal'] ?? ''}',
                            date: subMeta,
                            status: status,
                            statusColor: isCancelled
                                ? Colors.red
                                : (isDone ? const Color(0xFF27AE60) : const Color(0xFFD97706)),
                            icon: Icons.medical_services_outlined,
                          ),
                        ),
                        if (canCancel)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: () {
                                vetProv.cancelReservation(r['id'], reason: 'إلغاء من بوابة العميل');
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تم إلغاء الحجز بنجاح'),
                                    backgroundColor: Colors.orange,
                                  ),
                                );
                              },
                              icon: const Icon(Icons.cancel_outlined, size: 15, color: Colors.red),
                              label: const Text(
                                'إلغاء الموعد',
                                style: TextStyle(fontFamily: 'TajawalM', fontSize: 11.5, color: Colors.red),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                }),
            ] else if (_portalTabIndex == 1) ...[
              if (matchedInvoices.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      'لا توجد فواتير مسجلة حتى الآن',
                      style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                    ),
                  ),
                )
              else
                ...matchedInvoices.take(8).map((inv) {
                  final grand = ((inv['grandTotal'] as num?) ?? 0).toDouble();
                  final rem = ((inv['remainingAmount'] as num?) ?? 0).toDouble();
                  final payStatus = (inv['paymentStatus'] ?? 'غير مدفوعة').toString();
                  final isPaid = payStatus == 'مدفوعة';
                  return _buildAppointmentItem(
                    _AppointmentData(
                      title: 'فاتورة #${inv['id']} (${grand.toStringAsFixed(2)} ر.س)',
                      date: '${inv['date'] ?? ''} • المتبقي: ${rem.toStringAsFixed(2)} ر.س',
                      status: payStatus,
                      statusColor: isPaid ? const Color(0xFF27AE60) : const Color(0xFFD97706),
                      icon: Icons.receipt_long_outlined,
                    ),
                  );
                }),
            ] else if (_portalTabIndex == 2) ...[
              if (matchedLabOrders.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      'لا توجد نتائج تحاليل مخبرية مسجلة حتى الآن',
                      style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                    ),
                  ),
                )
              else
                ...matchedLabOrders.take(8).map((o) {
                  final isApproved = o.status == SampleStatus.approved && o.hasReportableResults;
                  final isRejected = o.status == SampleStatus.rejected;
                  final dateStr =
                      '${o.orderDate.year}-${o.orderDate.month.toString().padLeft(2, '0')}-${o.orderDate.day.toString().padLeft(2, '0')}';
                  final data = _AppointmentData(
                      title: '${o.testCategory} - ${o.patientName}',
                      date: 'باركود: ${o.barcode} • $dateStr${isApproved ? " • ${o.results.length} مؤشر معتمد" : ""}',
                      status: isApproved ? 'معتمد (جاهز)' : (isRejected ? 'مرفوض' : (o.awaitingCollection ? 'بانتظار السحب' : 'قيد الفحص')),
                      statusColor: isApproved
                          ? const Color(0xFF27AE60)
                          : (isRejected ? Colors.red : const Color(0xFF2563EB)),
                      icon: Icons.biotech_outlined,
                  );
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildAppointmentItem(data),
                      if (isApproved)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            onPressed: () async {
                              try {
                                await LabExportService.exportInvoiceHtml(LabInvoiceLink(
                                  invoiceId: o.invoiceId, customerName: userName, customerPhone: userPhone,
                                  date: o.orderDate, totalAmount: o.testPrice, labOrders: [o],
                                ));
                              } on Exception catch (error) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                  content: Text(error.toString().replaceFirst('Exception: ', '')),
                                ));
                              }
                            },
                            icon: const Icon(Icons.download_outlined),
                            label: const Text('تقرير النتيجة'),
                          ),
                        ),
                    ],
                  );
                }),
            ] else ...[
              if (matchedAnimals.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      'لا توجد حيوانات مسجلة في ملفك حتى الآن',
                      style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                    ),
                  ),
                )
              else
                ...matchedAnimals.map((a) {
                  final heads = (a['headCount'] as num?)?.toInt() ?? 1;
                  return _buildAppointmentItem(
                    _AppointmentData(
                      title: '${a['name'] ?? 'حيوان'} (${a['species'] ?? 'غير محدد'})',
                      date: 'السلالة: ${a['breed'] ?? '-'} • العدد: $heads رأس',
                      status: (a['vaxStatus'] ?? 'مسجل').toString(),
                      statusColor: const Color(0xFF27AE60),
                      icon: Icons.pets_outlined,
                    ),
                  );
                }),
            ],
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
        Expanded(
          child: Column(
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
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 14,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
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
