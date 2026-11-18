import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../providers/locale_provider.dart';
import '../../services/auth_service.dart';

/// شاشة تعيين كلمة مرور جديدة.
/// بتفتح أوتوماتيك لما المستخدم يدوس على رابط "استعادة كلمة المرور" من الإيميل (شوف _AppStartup في main.dart).
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  /// عشان ما نفتحش الشاشة مرتين لو الحدث وصل من أكتر من مصدر
  static bool isOpen = false;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    ResetPasswordScreen.isOpen = true;
  }

  @override
  void dispose() {
    ResetPasswordScreen.isOpen = false;
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final isArabic = context.read<LocaleProvider>().isArabic;

    // لو مفيش جلسة يبقى الرابط منتهي أو اتفتح قبل كده
    if (Supabase.instance.client.auth.currentSession == null) {
      setState(() => _error = isArabic
          ? 'الرابط منتهي أو اتستخدم قبل كده. اطلب رابط جديد من "نسيت كلمة المرور".'
          : 'This link has expired or was already used. Request a new one from "Forgot password".');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await AuthService().updatePassword(_passwordController.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(isArabic ? 'تم تغيير كلمة المرور بنجاح ✅' : 'Password updated successfully ✅'),
      ));
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on AuthException catch (e) {
      if (!mounted) return;
      final m = e.message.toLowerCase();
      setState(() => _error = m.contains('different from the old')
          ? (isArabic ? 'كلمة المرور الجديدة لازم تختلف عن القديمة' : 'New password must be different from the old one')
          : e.message);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<LocaleProvider>().isArabic;

    return Scaffold(
      appBar: AppBar(title: Text(isArabic ? 'كلمة مرور جديدة' : 'New password')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isArabic ? 'اكتب كلمة المرور الجديدة' : 'Choose a new password',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isArabic ? '6 حروف أو أرقام على الأقل' : 'At least 6 characters',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        hintText: isArabic ? 'كلمة المرور الجديدة' : 'New password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (v) => (v == null || v.length < 6)
                          ? (isArabic ? 'كلمة المرور لازم تكون 6 حروف على الأقل' : 'Password must be at least 6 characters')
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _confirmController,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        hintText: isArabic ? 'تأكيد كلمة المرور' : 'Confirm password',
                        prefixIcon: const Icon(Icons.lock_outline),
                      ),
                      validator: (v) => v != _passwordController.text
                          ? (isArabic ? 'كلمتين المرور مش متطابقين' : 'Passwords do not match')
                          : null,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center),
                    ],
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _save,
                      child: _isLoading
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : Text(isArabic ? 'حفظ كلمة المرور' : 'Save password'),
                    ),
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
