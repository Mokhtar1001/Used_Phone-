import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/auth_service.dart';
import '../../providers/locale_provider.dart';
import 'reset_password_screen.dart';

/// شاشة استعادة كلمة المرور بالكود، بنفس هوية إيميلات MERCHNT.
/// 1) الإيميل  2) الكود اللي وصل على الإيميل  3) تفتح شاشة كلمة المرور الجديدة
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // ألوان الهوية (نفس الإيميلات)
  static const _ink = Color(0xFF1C1C1C);
  static const _gold = Color(0xFFC9971F);
  static const _cream = Color(0xFFF7F6F3);
  static const _body = Color(0xFF4A4846);
  static const _muted = Color(0xFF8C8A85);

  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _emailFormKey = GlobalKey<FormState>();
  final _codeFormKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _codeSent = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (!_emailFormKey.currentState!.validate()) return;
    final isArabic = context.read<LocaleProvider>().isArabic;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await AuthService().sendPasswordReset(_emailController.text.trim());
      if (!mounted) return;
      setState(() => _codeSent = true);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(isArabic ? 'بعتنالك الكود. شوف الإيميل (والـ Spam كمان).' : 'Code sent. Check your inbox (and spam).'),
      ));
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _verifyCode() async {
    if (!_codeFormKey.currentState!.validate()) return;
    final isArabic = context.read<LocaleProvider>().isArabic;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await AuthService().verifyRecoveryCode(
        _emailController.text.trim(),
        _codeController.text.trim(),
      );
      if (!mounted) return;

      // الحدث passwordRecovery ممكن يفتح ResetPasswordScreen لوحده (من main.dart).
      // نستنى شوية، ولو ماتفتحتش نفتحها إحنا.
      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      if (!ResetPasswordScreen.isOpen) {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ResetPasswordScreen()),
        );
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      final m = e.message.toLowerCase();
      setState(() => _error = (m.contains('expired') || m.contains('invalid'))
          ? (isArabic ? 'الكود غلط أو منتهي. اطلب كود جديد.' : 'Invalid or expired code. Request a new one.')
          : e.message);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ---------- مكونات الشكل ----------

  Widget _brandHeader() {
    return Container(
      width: double.infinity,
      color: _ink,
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      child: Column(
        children: [
          const Text(
            'MERCHNT',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 14),
          Container(width: 42, height: 3, color: _gold),
        ],
      ),
    );
  }

  Widget _eyebrow(String text) => Text(
        text.toUpperCase(),
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: _gold,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      );

  Widget _title(String text) => Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: _ink, fontSize: 26, fontWeight: FontWeight.w700),
      );

  Widget _subtitle(String text) => Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: _body, fontSize: 15, height: 1.8),
      );

  Widget _errorText() => _error == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Text(_error!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
        );

  Widget _primaryButton(String label, VoidCallback onPressed) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _ink,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _ink.withOpacity(0.6),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        child: _isLoading
            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : Text(label),
      ),
    );
  }

  InputDecoration _fieldDecoration({required String hint, IconData? icon}) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c, width: w),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _muted),
      prefixIcon: icon == null ? null : Icon(icon, color: _muted),
      filled: true,
      fillColor: _cream,
      enabledBorder: border(const Color(0xFFE5E3DF)),
      focusedBorder: border(_gold, 2),
      errorBorder: border(Colors.red),
      focusedErrorBorder: border(Colors.red, 2),
    );
  }

  Widget _emailStep(bool isArabic) {
    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _eyebrow(isArabic ? 'استعادة كلمة المرور' : 'Password Reset'),
          const SizedBox(height: 12),
          _title(isArabic ? 'اكتب إيميلك' : 'Enter your email'),
          const SizedBox(height: 14),
          _subtitle(isArabic
              ? 'هنبعتلك كود تقدر تعمل بيه كلمة مرور جديدة.'
              : "We'll send you a code to choose a new password."),
          const SizedBox(height: 26),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _fieldDecoration(
              hint: isArabic ? 'البريد الإلكتروني' : 'Email address',
              icon: Icons.email_outlined,
            ),
            validator: (v) => (v == null || !v.contains('@')) ? (isArabic ? 'بريد إلكتروني غير صحيح' : 'Invalid email') : null,
          ),
          _errorText(),
          const SizedBox(height: 24),
          _primaryButton(isArabic ? 'إرسال الكود' : 'Send code', _sendCode),
        ],
      ),
    );
  }

  Widget _codeStep(bool isArabic) {
    return Form(
      key: _codeFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _eyebrow(isArabic ? 'تحقق' : 'Verification'),
          const SizedBox(height: 12),
          _title(isArabic ? 'اكتب الكود' : 'Enter the code'),
          const SizedBox(height: 14),
          _subtitle(isArabic
              ? 'بعتنا كود على\n${_emailController.text.trim()}'
              : 'We sent a code to\n${_emailController.text.trim()}'),
          const SizedBox(height: 26),
          TextFormField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 8,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 10, color: _ink),
            decoration: _fieldDecoration(hint: isArabic ? 'الكود' : 'Code').copyWith(
              counterText: '',
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _gold, width: 2),
              ),
            ),
            validator: (v) => (v == null || v.trim().length < 6)
                ? (isArabic ? 'اكتب الكود كامل' : 'Enter the full code')
                : null,
          ),
          _errorText(),
          const SizedBox(height: 24),
          _primaryButton(isArabic ? 'تأكيد' : 'Verify', _verifyCode),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _isLoading
                ? null
                : () => setState(() {
                      _codeSent = false;
                      _codeController.clear();
                      _error = null;
                    }),
            style: TextButton.styleFrom(foregroundColor: _gold),
            child: Text(isArabic ? 'غيّر الإيميل أو ابعت كود جديد' : 'Change email or resend code'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<LocaleProvider>().isArabic;

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _cream,
        foregroundColor: _ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  color: Colors.white,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _brandHeader(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(26, 36, 26, 30),
                        child: _codeSent ? _codeStep(isArabic) : _emailStep(isArabic),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}