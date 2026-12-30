import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../compnanet/app_colors.dart';
import '../../../prov/website_settings_provider.dart';

import '../erp_shared_widgets.dart';

class ArticlesScreen extends StatefulWidget {
  final VoidCallback onBack;
  const ArticlesScreen({super.key, required this.onBack});

  @override
  State<ArticlesScreen> createState() => _ArticlesScreenState();
}

class _ArticlesScreenState extends State<ArticlesScreen> {
  int _selectedArticleIndex = 0;
  bool _viewingDetails = false;

  void _showAddArticleDialog(WebsiteSettingsProvider webProv) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String selectedImage = 'assets/images/artecl.png'; // default image

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(controllers: [titleCtrl, descCtrl], child: StatefulBuilder(
        builder: (ctx2, setDlgState) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              constraints: BoxConstraints(
                maxWidth: 550,
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Dialog Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close, color: AppColors.textGray, size: 22),
                          onPressed: () => Navigator.of(ctx).pop(),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'إضافة مقالة :',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 14.5,
                            color: Colors.red[800] ?? AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        ElevatedButton(
                          onPressed: () {
                            if (titleCtrl.text.trim().isNotEmpty) {
                              webProv.addArticle(
                                title: titleCtrl.text.trim(),
                                description: descCtrl.text.trim(),
                                image: selectedImage,
                              );
                              setState(() {
                                _selectedArticleIndex = webProv.articles.length - 1;
                              });
                              Navigator.of(ctx).pop();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F6224),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                          ),
                          child: const Text(
                            'إضافة',
                            style: TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFEEEEEE)),

                  // Dialog Body
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Large Image Uploader Placeholder
                          Center(
                            child: Stack(
                              children: [
                                Container(
                                  width: double.infinity,
                                  height: 160,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF9F9FB),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFFE5E7EB)),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // Owl/cat vector icon simulated
                                      Container(
                                        width: 60,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          color: Colors.blue[50]?.withValues(alpha: 0.5),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(Icons.face, size: 36, color: Colors.blue[600]),
                                      ),
                                      const SizedBox(height: 10),
                                      const Text(
                                        'قم بإضافة صورة المقالة',
                                        style: TextStyle(
                                          fontFamily: 'TajawalR',
                                          fontSize: 12,
                                          color: AppColors.textGray,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Positioned(
                                  bottom: 12,
                                  right: 12,
                                  child: GestureDetector(
                                    onTap: () {
                                      // Toggle mock images on tap
                                      final imagesList = [
                                        'assets/images/artecl.png',
                                        'assets/images/Article.png',
                                        'assets/images/Article2.png',
                                        'assets/images/Article3.png',
                                      ];
                                      final nextIdx = (imagesList.indexOf(selectedImage) + 1) % imagesList.length;
                                      setDlgState(() {
                                        selectedImage = imagesList[nextIdx];
                                      });
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('تم تبديل صورة المقالة التجريبية'),
                                          duration: Duration(milliseconds: 500),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.red[800] ?? AppColors.primary,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.15),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          )
                                        ],
                                      ),
                                      child: const Icon(Icons.upload, color: Colors.white, size: 16),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Title field
                          _buildLabel('عنوان المقالة :'),
                          const SizedBox(height: 8),
                          _buildTextField(titleCtrl, 'العنوان'),
                          const SizedBox(height: 18),

                          // Description field
                          _buildLabel('وصف المقالة :'),
                          const SizedBox(height: 8),
                          _buildTextField(descCtrl, 'الوصف', maxLines: 5),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      )),
    );
  }

  void _showEditArticleDialog(WebsiteSettingsProvider webProv, int index) {
    final article = webProv.articles[index];
    final titleCtrl = TextEditingController(text: article['title']);
    final descCtrl = TextEditingController(text: article['description']);
    String selectedImage = article['image'] ?? 'assets/images/artecl.png';

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => ErpManagedControllers(controllers: [titleCtrl, descCtrl], child: StatefulBuilder(
        builder: (ctx2, setDlgState) => Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              constraints: BoxConstraints(
                maxWidth: 550,
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Dialog Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close, color: AppColors.textGray, size: 22),
                          onPressed: () => Navigator.of(ctx).pop(),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'تعديل مقالة :',
                          style: TextStyle(
                            fontFamily: 'TajawalM',
                            fontSize: 14.5,
                            color: Colors.red[800] ?? AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        ElevatedButton(
                          onPressed: () {
                            if (titleCtrl.text.trim().isNotEmpty) {
                              webProv.updateArticle(
                                index,
                                title: titleCtrl.text.trim(),
                                description: descCtrl.text.trim(),
                                image: selectedImage,
                              );
                              Navigator.of(ctx).pop();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F6224),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                          ),
                          child: const Text(
                            'تعديل',
                            style: TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFEEEEEE)),

                  // Dialog Body
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Large Image Uploader Placeholder
                          Center(
                            child: Stack(
                              children: [
                                Container(
                                  width: double.infinity,
                                  height: 160,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF9F9FB),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFFE5E7EB)),
                                    image: DecorationImage(
                                      image: AssetImage(selectedImage),
                                      fit: BoxFit.cover,
                                      onError: (_, __) {},
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 12,
                                  right: 12,
                                  child: GestureDetector(
                                    onTap: () {
                                      final imagesList = [
                                        'assets/images/artecl.png',
                                        'assets/images/Article.png',
                                        'assets/images/Article2.png',
                                        'assets/images/Article3.png',
                                      ];
                                      final nextIdx = (imagesList.indexOf(selectedImage) + 1) % imagesList.length;
                                      setDlgState(() {
                                        selectedImage = imagesList[nextIdx];
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.red[800] ?? AppColors.primary,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.15),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          )
                                        ],
                                      ),
                                      child: const Icon(Icons.upload, color: Colors.white, size: 16),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Title field
                          _buildLabel('عنوان المقالة :'),
                          const SizedBox(height: 8),
                          _buildTextField(titleCtrl, 'العنوان'),
                          const SizedBox(height: 18),

                          // Description field
                          _buildLabel('وصف المقالة :'),
                          const SizedBox(height: 8),
                          _buildTextField(descCtrl, 'الوصف', maxLines: 5),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      )),
    );
  }

  void _showDeleteArticleDialog(WebsiteSettingsProvider webProv, int index) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'تأكيد الحذف',
            style: TextStyle(fontFamily: 'TajawalM', fontSize: 16, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'هل أنت متأكد من حذف هذه المقالة؟',
            style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: Colors.red[800]),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('إلغاء', style: TextStyle(fontFamily: 'TajawalM', color: AppColors.textGray)),
            ),
            ElevatedButton(
              onPressed: () {
                webProv.deleteArticle(index);
                setState(() {
                  _selectedArticleIndex = webProv.articles.isEmpty
                      ? 0
                      : _selectedArticleIndex.clamp(0, webProv.articles.length - 1);
                  if (webProv.articles.isEmpty) _viewingDetails = false;
                });
                Navigator.of(ctx).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[800] ?? AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('حذف', style: TextStyle(fontFamily: 'TajawalM')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarContent(WebsiteSettingsProvider webProv, int safeIndex) {
    final articles = webProv.articles;
    return Column(
      children: [
        // Sidebar Header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'المقالات',
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 15,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
              // Circular Add Button
              GestureDetector(
                onTap: () => _showAddArticleDialog(webProv),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.red[800] ?? AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 16),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFFEEEEEE)),

        // Scrollable List of Articles
        Expanded(
          child: articles.isEmpty
              ? const Center(
                  child: Text(
                    'لا توجد مقالات مضافة',
                    style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: articles.length,
                  itemBuilder: (context, index) {
                    final isSelected = index == safeIndex;
                    final article = articles[index];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedArticleIndex = index;
                          _viewingDetails = true; // Show details on mobile when tapped
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? (Colors.red[800] ?? AppColors.primary)
                                : const Color(0xFFE5E7EB),
                            width: isSelected ? 1.5 : 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: isSelected ? 0.04 : 0.01),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            )
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                article['title'] ?? '',
                                style: TextStyle(
                                  fontFamily: 'TajawalM',
                                  fontSize: 12.5,
                                  color: isSelected
                                      ? (Colors.red[800] ?? AppColors.primary)
                                      : AppColors.textDark,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.chevron_left,
                              size: 16,
                              color: isSelected
                                  ? (Colors.red[800] ?? AppColors.primary)
                                  : AppColors.textGray,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildDetailsContent(WebsiteSettingsProvider webProv, int safeIndex) {
    final articles = webProv.articles;
    if (articles.isEmpty) {
      return const Center(
        child: Text(
          'لا توجد مقالات مضافة',
          style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
        ),
      );
    }
    final article = articles[safeIndex];
    final imagePath = article['image'] ?? '';
    return Container(
      color: const Color(0xFFF9F9FB),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Details Action Header
          Row(
            children: [
              const Text(
                'تفاصيل المقالة :',
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 14.5,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              // Circular Delete Button
              GestureDetector(
                onTap: () => _showDeleteArticleDialog(webProv, safeIndex),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.delete, color: Colors.white, size: 16),
                ),
              ),
              const SizedBox(width: 10),
              // Circular Edit Button
              GestureDetector(
                onTap: () => _showEditArticleDialog(webProv, safeIndex),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.red[800] ?? AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit, color: Colors.white, size: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Scrollable Details
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Article Image
                  _buildDetailsLabel('صورة المقالة :'),
                  const SizedBox(height: 8),
                  if (imagePath.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        imagePath,
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 220,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5E7EB),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.image, size: 48, color: AppColors.textGray),
                        ),
                      ),
                    )
                  else
                    Container(
                      height: 220,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.image, size: 48, color: AppColors.textGray),
                    ),
                  const SizedBox(height: 18),

                  // Article Title
                  _buildDetailsLabel('عنوان المقالة :'),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Text(
                      article['title'] ?? '',
                      style: const TextStyle(
                        fontFamily: 'TajawalM',
                        fontSize: 13,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Article Description
                  _buildDetailsLabel('وصف المقالة :'),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Text(
                      article['description'] ?? '',
                      style: const TextStyle(
                        fontFamily: 'TajawalR',
                        fontSize: 12.5,
                        color: AppColors.textDark,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final webProv = context.watch<WebsiteSettingsProvider>();
    final articles = webProv.articles;
    final int safeIndex =
        articles.isEmpty ? 0 : _selectedArticleIndex.clamp(0, articles.length - 1);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool isWide = constraints.maxWidth >= 750;

          Widget mainContent;
          if (isWide) {
            mainContent = Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 320,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        left: BorderSide(color: Color(0xFFE5E7EB), width: 1),
                      ),
                    ),
                    child: _buildSidebarContent(webProv, safeIndex),
                  ),
                ),
                if (articles.isNotEmpty)
                  Expanded(
                    child: _buildDetailsContent(webProv, safeIndex),
                  ),
              ],
            );
          } else {
            if (_viewingDetails && articles.isNotEmpty) {
              mainContent = _buildDetailsContent(webProv, safeIndex);
            } else {
              mainContent = _buildSidebarContent(webProv, safeIndex);
            }
          }

          return Column(
            children: [
              // Breadcrumb Bar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                color: Colors.white,
                child: GestureDetector(
                  onTap: () {
                    if (!isWide && _viewingDetails) {
                      setState(() => _viewingDetails = false);
                    } else {
                      widget.onBack();
                    }
                  },
                  child: _buildBreadcrumb(isWide),
                ),
              ),
              const Divider(height: 1, color: Color(0xFFE5E7EB)),

              // Main Layout Content
              Expanded(child: mainContent),
            ],
          );
        },
      ),
    );
  }


  Widget _buildBreadcrumb(bool isWide) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 2,
      runSpacing: 4,
      children: [
        const Icon(Icons.home_outlined, size: 15, color: AppColors.textGray),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
        ),
        const Text(
          'الإدارة العامة',
          style: TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textGray),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
        ),
        const Text(
          'الموقع التعريفي',
          style: TextStyle(fontFamily: 'TajawalR', fontSize: 12.5, color: AppColors.textGray),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
        ),
        Text(
          'إعدادات الصفحة الرئيسية',
          style: TextStyle(
            fontFamily: 'TajawalM',
            fontSize: 12.5,
            color: (!isWide && _viewingDetails) ? AppColors.textGray : (Colors.red[800] ?? AppColors.primary),
            fontWeight: (!isWide && _viewingDetails) ? FontWeight.normal : FontWeight.bold,
          ),
        ),
        if (!isWide && _viewingDetails) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Icon(Icons.chevron_left, size: 14, color: AppColors.textGray),
          ),
          Text(
            'تفاصيل المقالة',
            style: TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 12.5,
              color: Colors.red[800] ?? AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDetailsLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'TajawalM',
        fontSize: 12.5,
        color: Colors.red[800] ?? AppColors.primary,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: 'TajawalM',
        fontSize: 12.5,
        color: Colors.red[800] ?? AppColors.primary,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController ctrl,
    String hint, {
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9FB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: TextField(
        controller: ctrl,
        textDirection: TextDirection.rtl,
        maxLines: maxLines,
        style: const TextStyle(
          fontFamily: 'TajawalR',
          fontSize: 13,
          color: AppColors.textDark,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontFamily: 'TajawalR',
            fontSize: 12,
            color: AppColors.textGray,
          ),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }
}
