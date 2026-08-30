import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../prov/auth_provider.dart';
import 'app_colors.dart';

class AppNavbar extends StatefulWidget {
  final int currentIndex;

  const AppNavbar({super.key, this.currentIndex = 0});

  @override
  State<AppNavbar> createState() => _AppNavbarState();
}

class _AppNavbarState extends State<AppNavbar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;

  final List<_NavItem> _items = [
    _NavItem(label: 'الرئيسية', index: 0),
    _NavItem(label: 'تعرف علينا', index: 1),
    _NavItem(label: 'الخدمات', index: 2),
    _NavItem(label: 'مقالات طبية', index: 3),
    _NavItem(label: 'اتصل بنا', index: 4),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateTo(BuildContext context, int index) {
    if (index == widget.currentIndex) return;
    const routes = {
      0: '/home',
      1: '/about',
      2: '/services',
      3: '/blog',
      4: '/contact',
    };
    final route = routes[index] ?? '/home';
    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final bool isWide = MediaQuery.of(context).size.width >= 850;

    return FadeTransition(
      opacity: _fadeAnim,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                // Logo + Name
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (isWide)
                      const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'مختبر المبادئ البيطري',
                            style: TextStyle(
                              fontFamily: 'TajawalM',
                              fontSize: 13,
                              color: AppColors.textDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'AL - MABADI VETERINARY LAP',
                            style: TextStyle(
                              fontFamily: 'TajawalR',
                              fontSize: 9,
                              color: AppColors.textGray,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const Spacer(),
                // Nav Items
                if (isWide)
                  Row(
                    children: _items.map((item) {
                      final bool isActive = item.index == widget.currentIndex;
                      return _NavButton(
                        label: item.label,
                        isActive: isActive,
                        onTap: () => _navigateTo(context, item.index),
                      );
                    }).toList(),
                  )
                else
                  _MobileMenuButton(
                    items: _items,
                    currentIndex: widget.currentIndex,
                    onNavigate: (index) => _navigateTo(context, index),
                  ),
                const SizedBox(width: 12),
                // Book Button / Login Button
                _BookButton(
                  onTap: () {
                    if (Provider.of<AuthProvider>(context, listen: false).isAuthenticated) {
                      _navigateTo(context, 4);
                    } else {
                      Navigator.of(context).pushNamed('/login');
                    }
                  },
                ),
                if (Provider.of<AuthProvider>(context).isAuthenticated) ...[
                  const SizedBox(width: 8),
                  // ERP Button
                  _ErpButton(
                    onTap: () => Navigator.of(context).pushNamed('/erp'),
                  ),
                  const SizedBox(width: 8),
                  // User icon
                  GestureDetector(
                    onTap: () => Navigator.of(context).pushNamed('/profile'),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_outline,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatefulWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_NavButton> createState() => _NavButtonState();
}

class _NavButtonState extends State<_NavButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: (widget.isActive || _hovered)
                ? AppColors.primary.withValues(alpha: 0.06)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 13,
              color: (widget.isActive || _hovered) ? AppColors.primary : AppColors.textDark,
              fontWeight: widget.isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

class _BookButton extends StatefulWidget {
  final VoidCallback onTap;
  const _BookButton({required this.onTap});

  @override
  State<_BookButton> createState() => _BookButtonState();
}

class _BookButtonState extends State<_BookButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final bool isLoggedIn = authProvider.isAuthenticated;
    final String label = isLoggedIn ? 'احجز موعد' : 'تسجيل دخول';
    final Color buttonColor = isLoggedIn
        ? (_hovered ? const Color(0xFF219653) : const Color(0xFF27AE60))
        : (_hovered ? const Color(0xFF5D0909) : AppColors.primary);
    final Color shadowColor = isLoggedIn ? const Color(0xFF27AE60) : AppColors.primary;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(
            color: buttonColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: shadowColor.withValues(alpha: 0.2),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'TajawalM',
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class _ErpButton extends StatefulWidget {
  final VoidCallback onTap;
  const _ErpButton({required this.onTap});

  @override
  State<_ErpButton> createState() => _ErpButtonState();
}

class _ErpButtonState extends State<_ErpButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _hovered
                  ? [const Color(0xFF4A0505), const Color(0xFF7A0C0C)]
                  : [const Color(0xFF7A0C0C), const Color(0xFF9B1212)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7A0C0C).withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.grid_view_rounded, color: Colors.white, size: 14),
              SizedBox(width: 6),
              Text(
                'نظام ERP',
                style: TextStyle(
                  fontFamily: 'TajawalM',
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _MobileMenuButton extends StatelessWidget {
  final List<_NavItem> items;
  final int currentIndex;
  final void Function(int) onNavigate;

  const _MobileMenuButton({
    required this.items,
    required this.currentIndex,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      icon: const Icon(Icons.menu, color: AppColors.textDark),
      color: Colors.white,
      onSelected: onNavigate,
      itemBuilder: (context) => items.map((item) {
        final bool isActive = item.index == currentIndex;
        return PopupMenuItem<int>(
          value: item.index,
          child: Text(
            item.label,
            style: TextStyle(
              fontFamily: 'TajawalM',
              color: isActive ? AppColors.primary : AppColors.textDark,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _NavItem {
  final String label;
  final int index;
  _NavItem({required this.label, required this.index});
}
