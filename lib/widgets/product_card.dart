import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../screens/product_details_screen.dart';
import '../providers/database_provider.dart'; // تأكد أن المسار صحيح حسب مكان الملف عندك

class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  // في ملف product_card.dart
  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseProvider>();
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailsScreen(product: product),
          ),
        );
      },
      child: Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Column(
          children: [
            // ... دور على الجزء ده في الكود عندك واستبدله باللي تحت ...
            Stack(
              children: [
                Hero(
                  tag: 'product_image_${product.id}',
                  child: AspectRatio(
                    aspectRatio: 1.1,
                    child: CachedNetworkImage(
                      imageUrl: product.image,
                      fit: BoxFit.contain,
                      // ... باقي خصائص الصورة كما هي عندك ...
                      placeholder: (context, url) => Container(
                        color: Colors.grey[100],
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (context, url, error) =>
                          const Icon(Icons.broken_image),
                    ),
                  ),
                ),
                // --- هذا هو الجزء الجديد الذي أضفناه (أيقونة القلب) ---
                Positioned(
                  top: 5,
                  right: 5,
                  child: IconButton(
                    icon: Icon(
                      db.wishlistItems.contains(product.id.toString())
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: db.wishlistItems.contains(product.id.toString())
                          ? Colors.red
                          : Colors.grey,
                    ),
                    onPressed: () {
                      final user = Supabase.instance.client.auth.currentUser;

                      if (user == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "يرجى تسجيل الدخول لإضافة المنتج للمفضلة",
                            ),
                            backgroundColor: Colors.black,
                          ),
                        );
                      } else {
                        db.toggleFavorite(product);
                      }
                    },
                  ),
                ),
              ],
            ),

            // 👈 أنت ستقف هنا وتضغط Enter وتلصق ما يلي:
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Column(
                children: [
                  Text(
                    product.name,
                    style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                  ), // الفاصلة هنا
                  const SizedBox(height: 5), // مسافة صغيرة
                  Text(
                    "${product.price} EGP",
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  _AddBtn(product: product),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- أزرار التحكم المحسنة ---

// ignore: unused_element
class _AddBtn extends StatelessWidget {
  final Product product;
  const _AddBtn({required this.product});

  @override
  Widget build(BuildContext context) {
    // استخدم Consumer لربط زر الإضافة بالـ CartProvider
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        final cartItem = cart.items[product.id.toString()];
        final int quantity = cartItem?.quantity ?? 0;

        return ElevatedButton(
          onPressed: () {
            cart.addToCart(product);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            // استخدم double.infinity هنا عادي لأننا شلنا الـ Row اللي كان خانق الزرار
            minimumSize: const Size(double.infinity, 35),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            quantity > 0 ? "$quantity + في السلة" : "أضف للسلة",
            style: GoogleFonts.cairo(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ); // قفلة الـ ElevatedButton
      }, // قفلة الـ builder
    ); // قفلة الـ Consumer
  } // قفلة الـ build
} // قفلة الـ class (هذا هو القوس الذي يبحث عنه سطر 139)
