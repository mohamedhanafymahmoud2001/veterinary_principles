import 'package:flutter/material.dart';
import '../../../compnanet/app_colors.dart';
import 'about_company_screen.dart';
import 'services_screen.dart';
import 'articles_screen.dart';
import 'social_media_screen.dart';
import 'about_us_section_screen.dart';
import 'work_team_screen.dart';
import 'founding_journey_screen.dart';

class WebsiteSettingsScreen extends StatefulWidget {
  const WebsiteSettingsScreen({super.key});

  @override
  State<WebsiteSettingsScreen> createState() => _WebsiteSettingsScreenState();
}

class _WebsiteSettingsScreenState extends State<WebsiteSettingsScreen> {
  String? _activeSubScreen;

  // About Company state
  String _aboutTitle = 'نبذة عن الشركة';
  String _aboutDescription =
      'شركة المبادئ البيطرية، تأسست عام 2017م في المملكة العربية السعودية، وهي إحدى الشركات الرائدة في تقديم الخدمات والحلول البيطرية المتكاملة. منذ تأسيسها، التزمت الشركة بتعزيز صحة الحيوانات وتحسين إنتاجية الثروة الحيوانية من خلال دمج الخبرة العلمية والتكنولوجيا الحديثة.';
  int _aboutAnimalsCount = 132;
  int _aboutYearsExperience = 8;
  List<String> _aboutImages = ['assets/images/center.png', 'assets/images/center2.png'];

  // Ad Banner state
  String _bannerTitle = 'مرحبا بكم في مركزنا البيطري';
  String _bannerDescription = 'رعاية متكاملة لحيوانك من خلال خدماتنا المخصصة';

  // Services state
  List<Map<String, String>> _services = [
    {
      'title': 'الصيدلية',
      'description': 'أدوية ومستلزمات بيطرية موثوقة ومتوفرة دائماً',
    },
    {
      'title': 'العيادة',
      'description': 'رعاية بيطرية متكاملة وتشخيص احترافي',
    },
    {
      'title': 'المختبر',
      'description': 'تحاليل وفحوصات دقيقة بأحدث الأجهزة',
    },
  ];

  Widget _buildSubScreen() {
    switch (_activeSubScreen) {
      case 'articles':
        return ArticlesScreen(onBack: () => setState(() => _activeSubScreen = null));
      case 'social_media':
        return SocialMediaScreen(onBack: () => setState(() => _activeSubScreen = null));
      case 'about_us_section':
        return AboutUsSectionScreen(onBack: () => setState(() => _activeSubScreen = null));
      case 'work_team':
        return WorkTeamScreen(onBack: () => setState(() => _activeSubScreen = null));
      case 'founding_journey':
        return FoundingJourneyScreen(onBack: () => setState(() => _activeSubScreen = null));
      default:
        return _buildMainDashboard();
    }
  }

  void _showAboutCompanyDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => AboutCompanyDialog(
        title: _aboutTitle,
        description: _aboutDescription,
        animalsCount: _aboutAnimalsCount,
        yearsExperience: _aboutYearsExperience,
        images: _aboutImages,
        onSave: (title, description, animalsCount, yearsExperience, images) {
          setState(() {
            _aboutTitle = title;
            _aboutDescription = description;
            _aboutAnimalsCount = animalsCount;
            _aboutYearsExperience = yearsExperience;
            _aboutImages = images;
          });
        },
      ),
    );
  }

  void _showServicesDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ServicesDialog(
        services: _services,
        onSave: (updatedServices) {
          setState(() {
            _services = updatedServices;
          });
        },
      ),
    );
  }

  void _showAdBannerDialog() {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => AdBannerDialog(
        initialTitle: _bannerTitle,
        initialDescription: _bannerDescription,
        onSave: (newTitle, newDesc) {
          setState(() {
            _bannerTitle = newTitle;
            _bannerDescription = newDesc;
          });
        },
      ),
    );
  }

  Widget _buildMainDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breadcrumb
          _buildBreadcrumb(['الإدارة العامة', 'إدارة الموقع الإلكتروني']),
          const SizedBox(height: 20),

          // Section 1: Home Page Settings
          _buildSectionTitle('إعدادات الصفحة الرئيسية :'),
          const SizedBox(height: 14),
          LayoutBuilder(builder: (context, constraints) {
            final crossCount = constraints.maxWidth < 500
                ? 2
                : constraints.maxWidth < 800
                    ? 3
                    : 5;
            return GridView.count(
              crossAxisCount: crossCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.2,
              children: [
                _buildSettingCard(
                  icon: Icons.business_outlined,
                  label: 'نبذة عن الشركة',
                  onTap: _showAboutCompanyDialog,
                ),
                _buildSettingCard(
                  icon: Icons.design_services_outlined,
                  label: 'الخدمات المقدمة',
                  onTap: _showServicesDialog,
                ),
                _buildSettingCard(
                  icon: Icons.article_outlined,
                  label: 'المقالات',
                  onTap: () => setState(() => _activeSubScreen = 'articles'),
                ),
                _buildSettingCard(
                  icon: Icons.share_outlined,
                  label: 'التواصل الاجتماعي',
                  onTap: () => setState(() => _activeSubScreen = 'social_media'),
                ),
                _buildSettingCard(
                  icon: Icons.subtitles_outlined,
                  label: 'البانر الإعلاني',
                  onTap: _showAdBannerDialog,
                ),
              ],
            );
          }),
          const SizedBox(height: 28),

          // Section 2: Informational Page Settings
          _buildSectionTitle('إعدادات الصفحة التعريفية :'),
          const SizedBox(height: 14),
          LayoutBuilder(builder: (context, constraints) {
            final crossCount = constraints.maxWidth < 500
                ? 2
                : constraints.maxWidth < 800
                    ? 3
                    : 4;
            return GridView.count(
              crossAxisCount: crossCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.2,
              children: [
                _buildSettingCard(
                  icon: Icons.people_outline,
                  label: 'فقرة تعرف علينا',
                  onTap: () => setState(() => _activeSubScreen = 'about_us_section'),
                ),
                _buildSettingCard(
                  icon: Icons.groups_outlined,
                  label: 'فريق العمل',
                  onTap: () => setState(() => _activeSubScreen = 'work_team'),
                ),
                _buildSettingCard(
                  icon: Icons.timeline_outlined,
                  label: 'رحلة الإنشاء',
                  onTap: () => setState(() => _activeSubScreen = 'founding_journey'),
                ),
              ],
            );
          }),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildBreadcrumb(List<String> items) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.home_outlined, size: 15, color: AppColors.textGray),
          for (int i = 0; i < items.length; i++) ...[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
            ),
            Text(
              items[i],
              style: TextStyle(
                fontFamily: 'TajawalR',
                fontSize: 12.5,
                color: i == items.length - 1 ? AppColors.textDark : AppColors.textGray,
                fontWeight: i == items.length - 1 ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: Colors.red[800] ?? AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontFamily: 'TajawalM',
            fontSize: 14,
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingCard({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return _SettingCardHover(
      icon: icon,
      label: label,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildSubScreen();
  }
}

class _SettingCardHover extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SettingCardHover({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  State<_SettingCardHover> createState() => _SettingCardHoverState();
}

class _SettingCardHoverState extends State<_SettingCardHover> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Colors.red[800] ?? AppColors.primary;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: _hovered ? primaryColor.withValues(alpha: 0.05) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _hovered ? primaryColor.withValues(alpha: 0.3) : const Color(0xFFE5E7EB),
              width: _hovered ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _hovered ? 0.07 : 0.03),
                blurRadius: _hovered ? 12 : 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _hovered
                      ? primaryColor.withValues(alpha: 0.1)
                      : const Color(0xFFF4F6F8),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.icon,
                  size: 26,
                  color: _hovered ? primaryColor : AppColors.textGray,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.label,
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 12.5,
                  color: _hovered ? primaryColor : AppColors.textDark,
                  fontWeight: _hovered ? FontWeight.bold : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdBannerDialog extends StatefulWidget {
  final String initialTitle;
  final String initialDescription;
  final Function(String title, String description) onSave;

  const AdBannerDialog({
    super.key,
    required this.initialTitle,
    required this.initialDescription,
    required this.onSave,
  });

  @override
  State<AdBannerDialog> createState() => _AdBannerDialogState();
}

class _AdBannerDialogState extends State<AdBannerDialog> {
  bool _isEditing = false;
  late TextEditingController _titleController;
  late TextEditingController _descController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _descController = TextEditingController(text: widget.initialDescription);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        child: Container(
          width: 320,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: InkWell(
                  onTap: () => Navigator.pop(ctx),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(Icons.close, color: Colors.grey[600], size: 18),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'تمت العملية بنجاح',
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color burgundyColor = Color(0xFF8B1E24);
    const Color greenColor = Color(0xFF1B7A32);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        width: 520,
        padding: const EdgeInsets.all(24),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isEditing ? 'تعديل البانر الإعلاني :' : 'البانر الإعلاني :',
                    style: const TextStyle(
                      fontFamily: 'TajawalM',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          if (_isEditing) {
                            widget.onSave(
                              _titleController.text,
                              _descController.text,
                            );
                            Navigator.pop(context);
                            _showSuccessDialog(context);
                          } else {
                            setState(() => _isEditing = true);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: greenColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 22, vertical: 8),
                          minimumSize: const Size(60, 34),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Text(
                          _isEditing ? 'حفظ' : 'تعديل',
                          style: const TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(Icons.close,
                              color: Colors.grey[600], size: 20),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Title Section
              const Text(
                'العنوان :',
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: burgundyColor,
                ),
              ),
              const SizedBox(height: 8),
              if (_isEditing) ...[
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _titleController,
                    maxLength: 50,
                    onChanged: (_) => setState(() {}),
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 13.5,
                      color: Color(0xFF333333),
                    ),
                    decoration: const InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${_titleController.text.length} / 50',
                    style: const TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 12,
                      color: burgundyColor,
                    ),
                  ),
                ),
              ] else ...[
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _titleController.text,
                    style: const TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 13.5,
                      color: Color(0xFF333333),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),

              // Description Section
              const Text(
                'الوصف :',
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: burgundyColor,
                ),
              ),
              const SizedBox(height: 8),
              if (_isEditing) ...[
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _descController,
                    maxLines: 3,
                    maxLength: 80,
                    onChanged: (_) => setState(() {}),
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 13.5,
                      color: Color(0xFF333333),
                    ),
                    decoration: const InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${_descController.text.length} / 80',
                    style: const TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 12,
                      color: burgundyColor,
                    ),
                  ),
                ),
              ] else ...[
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _descController.text,
                    style: const TextStyle(
                      fontFamily: 'TajawalR',
                      fontSize: 13.5,
                      color: Color(0xFF333333),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

