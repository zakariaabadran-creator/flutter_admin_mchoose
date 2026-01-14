import '../widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/database_provider.dart';
import '../models/product_model.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        // جلب قائمة المفضلة من المصدر الموحد
        context.read<DatabaseProvider>().fetchWishlist();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "المفضلة",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<DatabaseProvider>(
        builder: (context, db, child) {
          // فلترة المنتجات بناءً على معرفات المفضلة الموجودة في Provider
          final favProducts = db.allProducts
              .where((p) => db.wishlistItems.contains(p['id'].toString()))
              .map((p) => Product.fromMap(p))
              .toList();

          debugPrint("🔍 UI Check: Fav Items = ${favProducts.length}");

          // حالة التحميل
          if (db.isLoading && favProducts.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.black,
                strokeWidth: 2,
              ),
            );
          }

          // عرض الشبكة في حالة وجود منتجات
          if (favProducts.isNotEmpty) {
            return GridView.builder(
              padding: const EdgeInsets.all(16), // زيادة الهامش للتناسق
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                // تم التعديل من 0.7 إلى 0.55 ليتناسب مع طول زجاجات العطور ومنع تداخل النص
                childAspectRatio: 0.55,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
              ),
              itemCount: favProducts.length,
              itemBuilder: (context, index) {
                // استخدام ValueKey يساعد Flutter في التعرف على العناصر عند الحذف/الإضافة السريع
                return ProductCard(
                  key: ValueKey(favProducts[index].id),
                  product: favProducts[index],
                );
              },
            );
          }

          // حالة القائمة الفارغة
          return _buildEmptyState();
        },
      ),
    );
  }

  // ميثود بناء حالة الواجهة الفارغة - محسنة بالكامل بـ const
  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.favorite_border_rounded,
            size: 80,
            color: Color(0xFFEEEEEE),
          ),
          SizedBox(height: 16),
          Text(
            "المفضلة فارغة حالياً",
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "المنتجات التي ستعجبك ستظهر هنا",
            style: TextStyle(fontSize: 12, color: Colors.black26),
          ),
        ],
      ),
    );
  }
}
