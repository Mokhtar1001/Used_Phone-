import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../core/theme.dart';
import '../core/responsive.dart';
import 'modern_nav_bar.dart' show ModernNavItem;

/// الهيدر العلوي الموحّد لكل شاشات العميل (لاب + موبايل).
/// - لاب/تابلت كبير: لوجو على اليسار، روابط أفقية في النص، وأيقونات/أفاتار على اليمين (trailing).
/// - موبايل: نفس اللوجو ونفس الأيقونات بس بأحجام أصغر، من غير روابط (الروابط مش مستخدمة دلوقتي).
class DesktopTopNav extends StatelessWidget implements PreferredSizeWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<ModernNavItem> items;
  final Widget? trailing;

  /// سهم رجوع على الموبايل فقط (للصفحات اللي مفيهاش AppBar تاني ومفتوحة من صفحة تانية)
  final bool showBack;

  const DesktopTopNav({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.items,
    this.trailing,
    this.showBack = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(76);

  @override
  Widget build(BuildContext context) {
    final mobile = Responsive.isMobile(context);
    final width = MediaQuery.sizeOf(context).width;
    final showName = width >= 420; // على الشاشات الضيقة جدًا بيظهر رمز اللوجو بس
    final canGoBack = mobile && showBack && Navigator.of(context).canPop();

    // اللوجو: ضغطة عليه ترجّع للصفحة الرئيسية
    final logo = InkWell(
      onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              'assets/images/merchnt_logo.svg',
              height: mobile ? 34 : 40,
              width: mobile ? 34 : 40,
            ), // vector: حاد على أي شاشة
            if (showName) ...[
              const SizedBox(width: 10),
              Text(
                'MERCHNT',
                style: TextStyle(
                  fontSize: mobile ? 19 : 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.charcoal,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return Container(
      color: AppTheme.pureWhite,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 76,
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppTheme.lightGray)),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: Responsive.maxContentWidth),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: mobile ? 12 : 32),
                child: Row(
                  children: [
                    if (canGoBack)
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                        color: AppTheme.charcoal,
                      ),
                    if (mobile)
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: logo,
                        ),
                      )
                    else ...[
                      logo,
                      const SizedBox(width: 48),
                      // روابط النافيجيشن
                      ...List.generate(items.length, (i) {
                        final item = items[i];
                        final selected = i == selectedIndex;
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(end: 4),
                          child: _TopNavLink(
                            label: item.label,
                            icon: selected ? item.selectedIcon : item.icon,
                            selected: selected,
                            onTap: () => onDestinationSelected(i),
                          ),
                        );
                      }),
                      const Spacer(),
                    ],
                    if (trailing != null) trailing!,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopNavLink extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TopNavLink({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  State<_TopNavLink> createState() => _TopNavLinkState();
}

class _TopNavLinkState extends State<_TopNavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.selected || _hovered;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: SizedBox(
            height: 76,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(widget.icon, size: 18, color: active ? AppTheme.charcoal : AppTheme.midGray),
                    const SizedBox(width: 7),
                    Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: widget.selected ? FontWeight.w600 : FontWeight.w500,
                        color: active ? AppTheme.charcoal : AppTheme.midGray,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  height: 2,
                  width: widget.selected ? 22 : 0,
                  color: AppTheme.gold,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// أيقونة صغيرة دائرية تستخدم في trailing الـ Top Nav (إشعارات/مفضلة/أفاتار)
/// بتصغر شوية على الموبايل عشان الأيقونات تكفي في الهيدر.
class TopNavIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const TopNavIconButton({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final m = Responsive.isMobile(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: m ? 2 : 4),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          padding: EdgeInsets.all(m ? 7 : 9),
          decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.offWhite),
          child: Icon(icon, size: m ? 18 : 19, color: AppTheme.charcoal),
        ),
      ),
    );
  }
}