import 'package:flutter/material.dart';
import 'package:flutter_admin_mchoose/models/product_model.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'providers/cart_provider.dart';
// استيراد الملفات (تأكد من مطابقة الأسماء في مشروعك)
import 'providers/database_provider.dart';
import 'screens/checkout_screen.dart';
import 'screens/favorites_screen.dart'; // السطر الصحيحimport 'screens/profile_screen.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'screens/profile_screen.dart'; // تأكد من أن اسم الملف صحيح
import 'screens/register_screen.dart';

void main() async {
  // 1. السطر ده هو اللي "بيصحي" الفلاتر قبل ما يعمل أي حاجة
  WidgetsFlutterBinding.ensureInitialized();

  // 2. انتظر حتى يتم الاتصال بـ Supabase (لازم الـ URL والـ Key بتوعك يكونوا صح)
  await Supabase.initialize(
    url: 'https://fownzdqpsjlbbhqhudcv.supabase.co', // ضع الرابط الخاص بك هنا
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZvd256ZHFwc2psYmJocWh1ZGN2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjY1MjAwMTYsImV4cCI6MjA4MjA5NjAxNn0.9edn-JU900hYHIm535NUZyzMtnGjq55zv1ooxrUarIs', // ضع المفتاح الخاص بك هنا
  );

  // 3. أخيراً، شغل التطبيق
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DatabaseProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

@override
Widget build(BuildContext context) {
  // جلب الجلسة الحالية لمرة واحدة عند بناء التطبيق

  return MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'MCHOOSE',
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.white,
      textTheme: GoogleFonts.cairoTextTheme(Theme.of(context).textTheme),
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.black,
        primary: Colors.black,
      ),
    ),
    // السطور دي تكون موجودة مرة واحدة بس فوق
    home: const AuthRedirector(),
    routes: {
      '/login': (_) => const LoginScreen(),
      '/register': (_) => const RegisterScreen(),
      '/main': (_) => const MainScreen(initialIndex: 0),
      '/checkout': (_) => const CheckoutScreen(),
      '/wishlist': (_) => const FavoritesScreen(),
      '/profile': (_) => const ProfileScreen(),
    },
  );
}

// ✅ كارت المنتج: تم إضافة الأنيميشن لزر المفضلة
class ProductItemCard extends StatefulWidget {
  final Map<String, dynamic> product;
  const ProductItemCard({super.key, required this.product});

  @override
  State<ProductItemCard> createState() => _ProductItemCardState();
}

class _ProductItemCardState extends State<ProductItemCard> {
  @override
  Widget build(BuildContext context) {
    // نتحقق إذا كان معرف المنتج موجوداً في قائمة المفضلة بالـ Provider
    final dbProvider = context.watch<DatabaseProvider>();
    final bool isInWishlist = dbProvider.wishlistItems.contains(
      widget.product['id'].toString(),
    );

    return Container(
      margin: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(15),
                ),
                child: Image.network(
                  widget.product['image'] ?? widget.product['image_url'] ?? '',
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 180,
                      color: Colors.grey[100],
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 180,
                    color: Colors.grey[200],
                    child: const Icon(Icons.broken_image, color: Colors.grey),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    context.read<DatabaseProvider>().toggleFavorite(
                      Product.fromMap(widget.product),
                    );
                  },
                  child: CircleAvatar(
                    backgroundColor: Colors.white.withValues(alpha: 0.9),
                    radius: 18,
                    // --- إضافة الأنيميشن هنا ---
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        isInWishlist ? Icons.favorite : Icons.favorite_border,
                        key: ValueKey<bool>(
                          isInWishlist,
                        ), // مفتاح ضروري لعمل الأنيميشن
                        color: isInWishlist ? Colors.red : Colors.grey,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Text(
              widget.product['name'] ?? 'منتج جديد',
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AuthRedirector extends StatelessWidget {
  const AuthRedirector({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        // حالة التحميل
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final session = snapshot.data?.session;

        if (session != null) {
          // ✅ لو مسجل دخول يفتح الشاشة الرئيسية
          return const MainScreen(initialIndex: 0);
        } else {
          // ❌ لو مش مسجل يفتح صفحة الدخول
          return const LoginScreen();
        }
      },
    );
  }
}

// هذا هو الكود الذي يبحث عنه البرنامج ولا يجده
// استبدل كلاس MyApp في ملف main.dart بهذا الكود
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MCHOOSE',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        textTheme: GoogleFonts.cairoTextTheme(Theme.of(context).textTheme),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.black,
          primary: Colors.black,
        ),
      ),
      // تصحيح سطر 64: تم إرجاع home لمكانها الصحيح داخل MaterialApp
      home: const AuthRedirector(),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/main': (_) => const MainScreen(initialIndex: 0), // تصحيح سطر 224
        '/checkout': (_) => const CheckoutScreen(),
        '/home': (_) => const MainScreen(initialIndex: 0), // تصحيح سطر 226
        '/wishlist': (_) => const FavoritesScreen(),
        '/profile': (_) => const ProfileScreen(),
      },
    );
  }
}
