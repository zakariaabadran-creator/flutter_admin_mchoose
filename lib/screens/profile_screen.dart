import 'package:flutter/material.dart';
import 'package:flutter_admin_mchoose/screens/login_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  final supabase = Supabase.instance.client;
  bool _isLoggingOut = false;

  // AnimationController لوميض الأفاتار
  late AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 1.0,
      end: 0.5,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // بيانات المستخدم الحالية
  User? get user => supabase.auth.currentUser;

  // دالة تسجيل الخروج
  Future<void> _signOut() async {
    setState(() => _isLoggingOut = true);
    try {
      await supabase.auth.signOut();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    } catch (e) {
      if (mounted) setState(() => _isLoggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String userName = user?.userMetadata?['full_name'] ?? "عميل MCHOOSE";
    final String userEmail = user?.email ?? "guest@mchoose.com";
    final String userCountry = user?.userMetadata?['country'] ?? "غير محدد";

    final bool isAdmin = userEmail == "zakariaabadran@gmail.com";

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "الملف الشخصي",
          style: GoogleFonts.montserrat(
            color: Colors.black,
            fontWeight: FontWeight.w900,
            fontSize: 26,
            letterSpacing: 2,
          ),
        ),
      ),
      body: _isLoggingOut
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
              child: Column(
                children: [
                  // الأفاتار مع وميض
                  _buildProfileHeader(userName, userEmail),

                  const SizedBox(height: 40),
                  const Divider(thickness: 1, color: Color(0xFFF5F5F5)),

                  // خيارات الملف الشخصي
                  _buildOption(
                    Icons.location_on_outlined,
                    "البلد",
                    trailing: Text(userCountry),
                  ),
                  _buildOption(Icons.language_outlined, "اللغات"),
                  _buildOption(Icons.favorite_border_outlined, "المفضلة"),
                  _buildOption(Icons.notifications_none_outlined, "الإشعارات"),
                  _buildOption(Icons.help_outline, "مركز المساعدة"),

                  // قسم الإدارة للمسؤول فقط
                  if (isAdmin) ...[
                    _buildAdminSectionHeader(),
                    _buildAdminAction(
                      title: "إضافة منتجات جديدة",
                      icon: Icons.add_business_outlined,
                      color: Colors.blueAccent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      ),
                    ),
                    _buildAdminAction(
                      title: "إدارة الطلبات",
                      icon: Icons.local_shipping_outlined,
                      color: Colors.green,
                      onTap: () {},
                    ),
                  ],

                  const SizedBox(height: 40),

                  // زر تسجيل الخروج أصغر وأسود
                  _buildLogoutButton(),

                  const SizedBox(height: 20),

                  // حذف الحساب بخط أصغر وأيقونة صغيرة
                  GestureDetector(
                    onTap: () {
                      // TODO: إضافة أكشن حذف الحساب
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          padding: const EdgeInsets.all(6),
                          child: const Icon(
                            Icons.logout,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'حذف الحساب',
                          style: TextStyle(fontSize: 14, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileHeader(String name, String email) {
    return Column(
      children: [
        FadeTransition(
          opacity: _animation,
          child: const CircleAvatar(
            radius: 50,
            backgroundColor: Color(0xFFF8F8F8),
            child: Icon(Icons.person_outline, size: 50, color: Colors.black),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          name,
          style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w900),
          textAlign: TextAlign.center,
        ),
        Text(
          email,
          style: GoogleFonts.montserrat(color: Colors.grey, fontSize: 13),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildOption(IconData icon, String title, {Widget? trailing}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.black, size: 22),
      title: Text(
        title,
        style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      trailing:
          trailing ??
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.black26),
      onTap: () {
        // TODO: ربط الوظائف حسب الحاجة
      },
    );
  }

  Widget _buildAdminSectionHeader() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          Expanded(child: Divider()),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              "CONTROL PANEL",
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 2,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(child: Divider()),
        ],
      ),
    );
  }

  Widget _buildAdminAction({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 14),
      ),
      trailing: const Icon(Icons.bolt, size: 16, color: Colors.amber),
    );
  }

  Widget _buildLogoutButton() {
    return SizedBox(
      width: 150,
      height: 40,
      child: ElevatedButton(
        onPressed: _signOut,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        child: Text(
          "تسجيل الخروج",
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
