import 'package:flutter/material.dart';
import '../../../compnanet/app_colors.dart';

class ArticlesScreen extends StatefulWidget {
  final VoidCallback onBack;
  const ArticlesScreen({super.key, required this.onBack});

  @override
  State<ArticlesScreen> createState() => _ArticlesScreenState();
}

class _ArticlesScreenState extends State<ArticlesScreen> {
  int _selectedArticleIndex = 0;
  bool _viewingDetails = false;

  final List<Map<String, String>> _articles = [
    {
      'title': 'كيف تختار الغذاء المناسب لحيوانك؟',
      'description':
          'أهمية الفحوصات الدورية للحيوانات الأليفة\nتُعد الفحوصات الدورية من الركائز الأساسية للحفاظ على صحة الحيوانات الأليفة وضمان تمتعها بحياة طويلة وصحية. فكثير من الأمراض والمشكلات الصحية قد تبدأ بشكل خفي دون أن تقوم بتدريب دون ظهور أعراض واضحة مما يجعل مراجعتها الأولى أمرًا صعبًا على المالك. إن زيارة الطبيب البيطري بانتظام لا تقتصر فقط على حالات المرض أو الإصابات، بل إن الرعاية الوقائية تعتبر جزءًا لا يتجزأ من الحفاظ على صحة الحيوان. فالطبيب البيطري يقوم بتقديم الفحوصات اللازمة لمتابعة نموه وتطوره، والتأكد من أن جميع المؤشرات الصحية ضمن المعدلات الطبيعية. خلال الزيارة الدورية، يقوم الطبيب البيطري بإجراء مجموعة من الفحوصات الأساسية التي تشمل قياس الوزن وفحص درجة الحرارة.',
      'image': 'assets/images/artecl.png',
    },
    {
      'title': 'كيف تختار الغذاء المناسب لحيوانك؟',
      'description': 'نص المقالة الثانية للتجريب حول رعاية الحيوانات الأليفة وتغذيتها وصحتها بشكل عام.',
      'image': 'assets/images/Article.png',
    },
    {
      'title': 'كيف تختار الغذاء المناسب لحيوانك؟',
      'description': 'نص المقالة الثالثة للتجريب حول صحة القطط والكلاب وأهمية الغذاء المتوازن.',
      'image': 'assets/images/Article2.png',
    },
    {
      'title': 'كيف تختار الغذاء المناسب لحيوانك؟',
      'description': 'نص المقالة الرابعة للتجريب حول أهمية الفحوصات الدورية للحيوانات الأليفة بانتظام.',
      'image': 'assets/images/Article3.png',
    },
  ];

  void _showAddArticleDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String selectedImage = 'assets/images/artecl.png'; // default mock image

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => StatefulBuilder(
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
                            if (titleCtrl.text.isNotEmpty) {
                              setState(() {
                                _articles.add({
                                  'title': titleCtrl.text,
                                  'description': descCtrl.text,
                                  'image': selectedImage,
                                });
                                _selectedArticleIndex = _articles.length - 1;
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
      ),
    );
  }

  void _showEditArticleDialog() {
    final article = _articles[_selectedArticleIndex];
    final titleCtrl = TextEditingController(text: article['title']);
    final descCtrl = TextEditingController(text: article['description']);
    String selectedImage = article['image'] ?? 'assets/images/artecl.png';

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      builder: (ctx) => StatefulBuilder(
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
                            if (titleCtrl.text.isNotEmpty) {
                              setState(() {
                                _articles[_selectedArticleIndex] = {
                                  'title': titleCtrl.text,
                                  'description': descCtrl.text,
                                  'image': selectedImage,
                                };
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
      ),
    );
  }

  void _showDeleteArticleDialog() {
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
                setState(() {
                  _articles.removeAt(_selectedArticleIndex);
                  _selectedArticleIndex = _articles.isNotEmpty ? 0 : 0;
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

  Widget _buildSidebarContent() {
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
                onTap: _showAddArticleDialog,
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
          child: _articles.isEmpty
              ? const Center(
                  child: Text(
                    'لا توجد مقالات مضافة',
                    style: TextStyle(fontFamily: 'TajawalR', fontSize: 13, color: AppColors.textGray),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: _articles.length,
                  itemBuilder: (context, index) {
                    final isSelected = index == _selectedArticleIndex;
                    final article = _articles[index];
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

  Widget _buildDetailsContent() {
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
                onTap: _showDeleteArticleDialog,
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
                onTap: _showEditArticleDialog,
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
                  if (_articles[_selectedArticleIndex]['image']!.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        _articles[_selectedArticleIndex]['image']!,
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.cover,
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
                      _articles[_selectedArticleIndex]['title'] ?? '',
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
                      _articles[_selectedArticleIndex]['description'] ?? '',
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
                    child: _buildSidebarContent(),
                  ),
                ),
                if (_articles.isNotEmpty)
                  Expanded(
                    child: _buildDetailsContent(),
                  ),
              ],
            );
          } else {
            if (_viewingDetails && _articles.isNotEmpty) {
              mainContent = _buildDetailsContent();
            } else {
              mainContent = _buildSidebarContent();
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
    return Row(
      mainAxisSize: MainAxisSize.min,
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
