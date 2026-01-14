import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../widgets/brand_logo.dart';
import 'main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  void _showForgotPasswordDialog() {
    final TextEditingController resetController = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        // استخدمنا dialogContext هنا
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        title: Text(
          "استعادة كلمة المرور",
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 18),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "أدخل بريدك الإلكتروني لإرسال رابط الاستعادة",
              style: GoogleFonts.cairo(fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            TextField(
              controller: resetController,
              decoration: const InputDecoration(
                hintText: "البريد الإلكتروني",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text("إلغاء", style: GoogleFonts.cairo(color: Colors.red)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.black),

            onPressed: () async {
              if (resetController.text.isNotEmpty) {
                try {
                  await Supabase.instance.client.auth.resetPasswordForEmail(
                    resetController.text.trim(),
                  );

                  // السطر ده هو السر: اتأكد إن الـ Dialog لسه مفتوح قبل ما تقفله
                  if (!dialogContext.mounted) return;

                  Navigator.pop(dialogContext);
                  _showError("تم إرسال رابط الاستعادة لبريدك");
                } catch (e) {
                  // نفس الكلام هنا قبل إظهار الخطأ
                  if (!dialogContext.mounted) return;
                  _showError("حدث خطأ، تأكد من البريد");
                }
              }
            },
            child: Text("إرسال", style: GoogleFonts.cairo(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // استخدام late final controllers لضمان تهيئتهم بشكل صحيح مرة واحدة
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool _obscureText = true;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    // التخلص من الـ controllers فوراً لمنع تسريب الذاكرة (Memory Leak)
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --- محرك تسجيل الدخول السريع ---
  Future<void> _login() async {
    // منع البدء في العملية إذا كان هناك محاولة جارية بالفعل
    if (_isLoading || !_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // التأكد من أن الـ Widget ما زال موجوداً قبل استخدام الـ Context
      // التأكد من أن الـ Widget ما زال موجوداً قبل استخدام الـ Context
      if (response.user != null && mounted) {
        // بنعرف الـ userData "مرة واحدة فقط" (السطر اللي كان عامل أزمة)
        final userData = await Supabase.instance.client
            .from('profiles')
            .select('is_admin')
            .eq('id', response.user!.id)
            .maybeSingle();

        if (!mounted) return;

        // بنحدد هل هو أدمن ولا لا بناءً على البيانات اللي جت
        final bool isAdmin =
            (userData != null) && (userData['is_admin'] == true);

        if (isAdmin) {
          // لو أدمن، وديه لصفحة البروفايل (Index 3)
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const MainScreen(initialIndex: 3),
            ),
          );
        } else {
          // لو مستخدم عادي، وديه للرئيسية (Index 0)
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const MainScreen(initialIndex: 0),
            ),
          );
        }
      }
    } on AuthException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError("حدث خطأ غير متوقع، حاول مرة أخرى");
    } finally {
      // إعادة تعيين الحالة فقط إذا كان المستخدم لا يزال في الصفحة
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _continueAsGuest() {
    Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false);
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.cairo()),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating, // لجعل الواجهة أكثر حداثة وسلاسة
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            // تحسين تجربة التمرير عند ظهور لوحة المفاتيح
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // استبدل الكود القديم بهذا السطر فقط
                  const BrandLogo(fontSize: 22), const SizedBox(height: 60),

                  _buildTextField(
                    _emailController,
                    "البريد الإلكتروني أو رقم الهاتف",
                    Icons.login_outlined,
                    type: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.isEmpty) return "يرجى إدخال البيانات";

                      // فحص هل المدخل إيميل (فيه علامة @) أو هاتف (أرقام فقط وطوله 10 أو أكثر)
                      bool isEmail = v.contains('@');
                      bool isPhone =
                          RegExp(r'^[0-9]+$').hasMatch(v) && v.length >= 10;

                      if (!isEmail && !isPhone) {
                        return "أدخل بريد صالح أو رقم هاتف صحيح";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    _passwordController,
                    "كلمة المرور",
                    Icons.lock_outline,
                    isPass: true,
                    validator: (v) => (v == null || v.length < 6)
                        ? "كلمة المرور قصيرة"
                        : null,
                  ),
                  // ... كود حقل كلمة المرور ...
                  const SizedBox(height: 10),
                  Align(
                    alignment:
                        Alignment.centerLeft, // لظهورها على اليسار بشكل شيك
                    child: TextButton(
                      onPressed: _showForgotPasswordDialog,
                      child: Text(
                        "نسيت كلمة المرور؟",
                        style: GoogleFonts.cairo(
                          color: Colors.black54,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // ... كود زر تسجيل الدخول ...
                  const SizedBox(height: 40),

                  _buildButton(
                    "تسجيل الدخول",
                    Colors.black,
                    Colors.white,
                    _login,
                  ),
                  const SizedBox(height: 15),
                  _buildButton(
                    "تصفح كضيف",
                    Colors.white,
                    Colors.black,
                    _continueAsGuest,
                    isOutlined: true,
                  ),

                  const SizedBox(height: 30),

                  _buildRedirectText("ليس لديك حساب؟", '/register'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButton(
    String text,
    Color bg,
    Color fg,
    VoidCallback? action, {
    bool isOutlined = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: isOutlined
          ? OutlinedButton(
              onPressed: action,
              style: OutlinedButton.styleFrom(
                // ignore: avoid_redundant_argument_values
                side: const BorderSide(width: 1.5, color: Colors.black),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              child: Text(
                text,
                style: GoogleFonts.cairo(
                  color: fg,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : ElevatedButton(
              onPressed: _isLoading ? null : action,
              style: ElevatedButton.styleFrom(
                backgroundColor: bg,
                foregroundColor: fg,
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
                      text,
                      style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                    ),
            ),
    );
  }

  Widget _buildTextField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    bool isPass = false,
    TextInputType? type,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      obscureText: isPass ? _obscureText : false,
      keyboardType: type,
      validator: validator,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.cairo(fontSize: 13, color: Colors.grey),
        prefixIcon: Icon(icon, color: Colors.black87, size: 20),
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
          style: GoogleFonts.cairo(color: Colors.black54, fontSize: 12),
          children: [
            TextSpan(text: text), // هيظهر هنا "ليس لديك حساب؟ " بالرصاصي
            TextSpan(
              text: "تسجيل مستخدم جديد", // هتظهر مرة واحدة بس
              style: GoogleFonts.cairo(
                color: const Color(0xFF000080), // اللون الكحلي
                fontWeight: FontWeight.bold,
                fontSize: 12,
                decoration: TextDecoration.underline, // إضافة الخط تحتها
                decorationColor: const Color(0xFF000080), // لون الخط كحلي برضه
              ),
            ),
          ],
        ),
      ),
    );
    // ... آخر حاجة عندك كانت دالة _buildRedirectText
  } // قفلة الدالة
} // 👈 زود القوس ده هنا عشان يقفل الكلاس نفسه
