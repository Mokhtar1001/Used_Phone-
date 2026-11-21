import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/constants.dart';
import '../models/profile.dart';

class AuthService {
  final _client = Supabase.instance.client;

  User? get currentUser => _client.auth.currentUser;
  bool get isLoggedIn => currentUser != null;
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    Map<String, dynamic>? address, // اختياري: بيتحفظ مؤقتًا لحد أول تسجيل دخول
  }) async {
    final res = await _client.auth.signUp(
      email: email,
      password: password,
      // الرابط اللي المستخدم هيرجع له بعد ما يدوس "تأكيد" في الإيميل
      emailRedirectTo: AppConstants.authRedirectUrl,
      data: {
        'full_name': fullName,
        'phone': phone,
        'role': 'customer', // العميل العادي دايمًا، الأدمن بيتحدد يدويًا من الداتابيز
        if (address != null) 'pending_address': address,
      },
    );
    // Supabase بيرجّع نجاح من غير ما يبعت إيميل لو الإيميل متسجل قبل كده (حماية من كشف الإيميلات).
    // بنكتشفها من identities الفاضية ونبلغ المستخدم.
    if (res.user != null && (res.user!.identities?.isEmpty ?? false)) {
      throw const AuthException('User already registered');
    }
    return res;
  }

  /// إعادة إرسال إيميل تأكيد الحساب
  Future<void> resendConfirmation(String email) async {
    await _client.auth.resend(
      type: OtpType.signup,
      email: email,
      emailRedirectTo: AppConstants.authRedirectUrl,
    );
  }

  /// إرسال رابط استعادة كلمة المرور
  Future<void> sendPasswordReset(String email) async {
    await _client.auth.resetPasswordForEmail(
      email,
      redirectTo: AppConstants.resetRedirectUrl,
    );
  }

  /// التحقق من كود استعادة كلمة المرور (بيفتح جلسة مؤقتة عشان يقدر يغيّر الباسورد)
  Future<void> verifyRecoveryCode(String email, String code) async {
    await _client.auth.verifyOTP(
      email: email,
      token: code,
      type: OtpType.recovery,
    );
  }

  /// تعيين كلمة مرور جديدة (بيتنادى بعد ما المستخدم يفتح رابط الاستعادة)
  Future<void> updatePassword(String newPassword) async {
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// تسجيل الدخول بجوجل. على الويب بيحوّل الصفحة لجوجل وبيرجع لنفس العنوان،
  /// وعلى التطبيق بيفتح المتصفح وبيرجع بـ deep link (AppConstants.oauthRedirectUrl).
  Future<bool> signInWithGoogle() {
    return _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb ? null : AppConstants.oauthRedirectUrl,
      queryParams: {'prompt': 'select_account'},
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<Profile?> getCurrentProfile() async {
    final user = currentUser;
    if (user == null) return null;

    final data = await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (data == null) return null;
    return Profile.fromJson(data);
  }

  Future<void> updateProfile({
    required String fullName,
    required String phone,
    String? avatarUrl,
  }) async {
    final user = currentUser;
    if (user == null) return;

    await _client.from('profiles').update({
      'full_name': fullName,
      'phone': phone,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
    }).eq('id', user.id);
  }
}
