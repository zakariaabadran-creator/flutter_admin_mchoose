import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart'; // تأكد أن لديك نموذج Product
import '../providers/database_provider.dart';
import '../widgets/product_card.dart'; // Widget لعرض المنتجات

// ======================= قسم الأقسام =======================
class CategoriesSection extends StatelessWidget {
  const CategoriesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseProvider>();

    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: db.categories.length,
        itemBuilder: (context, index) {
          final category = db.categories[index];
          final String categoryName = category['name'] ?? 'General';
          final String categoryId = category['id']?.toString() ?? categoryName;
          bool isSelected = db.selectedCategory == categoryName;

          IconData getCategoryIcon(String name) {
            if (name.contains('عطور')) return Icons.auto_awesome;
            if (name.contains('أحذية')) return Icons.directions_run;
            if (name.contains('شنط')) return Icons.shopping_bag;
            if (name.contains('أطفال')) return Icons.child_care;
            return Icons.category;
          }

          return GestureDetector(
            onTap: () {
              // تحديث القسم المحدد في الـ Provider
              db.selectCategory(categoryName);

              // الانتقال إلى صفحة القسم مع عرض المنتجات
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CategoryProductsScreen(
                    categoryName: categoryName,
                    categoryId: categoryId,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected ? Colors.black : Colors.grey[100],
                      boxShadow: [
                        if (isSelected)
                          const BoxShadow(color: Colors.black26, blurRadius: 8),
                      ],
                    ),
                    child: Icon(
                      getCategoryIcon(categoryName),
                      color: isSelected ? Colors.white : Colors.black54,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    categoryName,
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: isSelected ? Colors.black : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ======================= صفحة المنتجات حسب القسم =======================
class CategoryProductsScreen extends StatelessWidget {
  final String categoryName;
  final String categoryId;

  const CategoryProductsScreen({
    super.key,
    required this.categoryName,
    required this.categoryId,
  });

  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseProvider>();

    // تصفية المنتجات حسب القسم
    final List<Product> products = db.products
        .where((p) => p.categoryId.toString() == categoryId)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(categoryName), backgroundColor: Colors.black),
      body: products.isEmpty
          ? const Center(
              child: Text(
                'لا توجد منتجات في هذا القسم',
                style: TextStyle(fontSize: 16),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return ProductCard(product: product);
              },
            ),
    );
  }
}
