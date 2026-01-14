import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../widgets/brand_logo.dart'; // تأكد من المسار الصحيح لملف اللوجو اللي عملناه

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _passwordController;
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool _obscureText = true;

  @override
  void initState() {
    super.initState();
    // السطر اللي تحت ده هو اللي بيحل المشكلة
    _phoneController = TextEditingController();

    // تأكد برضه إن باقي الـ controllers موجودين هنا
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _nameController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    // 1. التحقق من المدخلات ومنع النقرات المتعددة
    if (_isLoading || !_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;

      // 2. إنشاء الحساب في Supabase Auth
      final AuthResponse res = await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        data: {'full_name': _nameController.text.trim()},
      );

      if (res.user != null) {
        // 3. تحديث جدول البروفايل (تأكد أن اسم الجدول 'profiles' في قاعدة بياناتك)
        await supabase.from('profiles').upsert({
          'id': res.user!.id,
          'full_name': _nameController.text.trim(),
          'is_admin': false,
          'created_at': DateTime.now().toIso8601String(),
        });

        if (!mounted) return;

        _showMessage(
          "مرحباً بك في MCHOOSE، تم إنشاء الحساب بنجاح!",
          isError: false,
        );

        // الانتقال للرئيسية وتنظيف مكدس الشاشات
        Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false);
      }
    } on AuthException catch (e) {
      _showMessage(e.message);
    } catch (e) {
      _showMessage("فشل الاتصال، يرجى التحقق من الإنترنت");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String msg, {bool isError = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.cairo()),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // ابحث عن آخر Button عندك وضعه تحته:
                const BrandLogo(fontSize: 22),
                const SizedBox(height: 60),
                _buildField(
                  _nameController,
                  "الاسم الكامل",
                  Icons.person_outline,
                  type: TextInputType.name,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? "يرجى إدخال الاسم" : null,
                ),
                const SizedBox(height: 16),
                _buildField(
                  _phoneController,
                  "رقم الهاتف",
                  Icons.phone_android_outlined,
                  type: TextInputType.phone, // بيخلي الكيبورد أرقام بس
                  validator: (v) =>
                      (v == null || v.isEmpty) ? "يرجى إدخال رقم الهاتف" : null,
                ),
                const SizedBox(height: 16),
                _buildField(
                  _emailController,
                  "البريد الإلكتروني",
                  Icons.email_outlined,
                  isEmail: true,
                  validator: (v) =>
                      (v == null || !v.contains('@')) ? "بريد غير صالح" : null,
                ),
                const SizedBox(height: 16),
                _buildField(
                  _passwordController,
                  "كلمة المرور",
                  Icons.lock_outline,
                  isPass: true,
                  validator: (v) => (v == null || v.length < 6)
                      ? "يجب أن تكون 6 أحرف على الأقل"
                      : null,
                ),

                const SizedBox(height: 40),

                // زر إنشاء الحساب المحسن
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _signUp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            "إنشاء الحساب",
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 30),
                _buildRedirectText("لديك حساب بالفعل؟ ", '/login'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    bool isPass = false,
    bool isEmail = false,
    TextInputType? type,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      obscureText: isPass ? _obscureText : false,
      keyboardType: isEmail
          ? TextInputType.emailAddress
          : (type ?? TextInputType.text),
      validator: validator,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.cairo(fontSize: 13, color: Colors.grey),
        prefixIcon: Icon(icon, color: Colors.black, size: 20),
        suffixIcon: isPass
            ? IconButton(
                icon: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  size: 18,
                  color: Colors.black54,
                ),
                onPressed: () => setState(() => _obscureText = !_obscureText),
              )
            : null,
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.black12),
        ),
        focusedBorder: const UnderlineInputBorder(
          // ignore: avoid_redundant_argument_values
          borderSide: BorderSide(width: 2, color: Colors.black),
        ),
        errorStyle: GoogleFonts.cairo(fontSize: 11),
      ),
    );
  }

  Widget _buildRedirectText(String text, String route) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: GoogleFonts.cairo(color: Colors.black54, fontSize: 13),
          children: [
            TextSpan(text: text), // هيظهر: لديك حساب بالفعل؟
            TextSpan(
              text: "سجل دخول الآن", // الكلمة اللي هتكون كحلي وتحتها خط
              style: GoogleFonts.cairo(
                color: const Color(0xFF000080),
                fontWeight: FontWeight.bold,
                decoration: TextDecoration.underline,
                decorationColor: const Color(0xFF000080),
              ),
            ),
          ],
        ),
      ),
    );
  }
} // 👈 دي آخر حاجة تكون في الملف ومافيش أي حاجة بعدها
