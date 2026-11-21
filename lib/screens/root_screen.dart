import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/auth_provider.dart';
import '../services/visit_service.dart';
import 'onboarding_screen.dart';
import 'welcome_screen.dart';
import 'customer/home_screen.dart';
import 'admin/admin_dashboard_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  bool? _onboardingSeen;
  bool _visitHandled = false;
  bool _adminCleaned = false;

  @override
  void initState() {
    super.initState();
    // شاشات الترحيب (Onboarding + Welcome) للتطبيق بس. على الموقع بنتخطاها خالص
    // ومفيش داعي نقرا SharedPreferences ولا نستنى لودينج.
    if (kIsWeb) {
      _onboardingSeen = true;
    } else {
      _checkOnboarding();
    }
  }

  Future<void> _checkOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _onboardingSeen = prefs.getBool('onboarding_seen') ?? false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // استنى لحد ما نتأكد هل المستخدم شاف شاشات الترحيب قبل كده ولا لأ
    if (_onboardingSeen == null || auth.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // الزيارة بتتسجل بعد ما نعرف مين المستخدم (عشان الأدمن مايتحسبش)
    if (!_visitHandled) {
      _visitHandled = true;
      if (!auth.isAdmin) VisitService().logVisit();
    }
    // أدمن سجل دخول بعد ما الزيارة اتسجلت كـ guest: نشيلها
    if (auth.isAdmin && !_adminCleaned) {
      _adminCleaned = true;
      VisitService().forgetGuestVisit();
    }

    if (!auth.isLoggedIn || auth.profile == null) {
      // على الموقع (Web): من غير شاشات ترحيب خالص - الزائر يدخل على الرئيسية ويتصفح المنتجات،
      // والأكشنز اللي محتاجة حساب (مفضلة/معاينة/شراء) بتطلب تسجيل دخول لحظة ما يستخدمها بس
      if (kIsWeb) return const HomeScreen();

      // التطبيق بس: أول مرة يفتح التطبيق -> يشوف شاشات الترحيب المتحركة،
      // وبعدها كل مرة يروح على طول لشاشة تسجيل الدخول
      return _onboardingSeen!
          ? const WelcomeScreen()
          : OnboardingScreen(onFinished: () => setState(() => _onboardingSeen = true));
    }

    // التوجيه حسب الدور: أدمن يروح للوحة التحكم، عميل عادي يروح للواجهة الرئيسية
    return auth.isAdmin ? const AdminDashboardScreen() : const HomeScreen();
  }
}