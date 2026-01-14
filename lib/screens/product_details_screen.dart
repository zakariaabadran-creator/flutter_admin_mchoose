import 'package:cached_network_image/cached_network_image.dart';
// ignore_for_file: curly_braces_in_flow_control_structures, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_admin_mchoose/screens/main_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/product_model.dart';
import '../providers/cart_provider.dart';
import '../providers/database_provider.dart';
// ignore: unused_import
import '../widgets/animated_add_to_cart.dart';
import 'checkout_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;
  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  // 🚀 دالة الإضافة للسلة - التحديث الفوري للـ UI قبل أي await
  Future<void> _handleAddToCart(
    BuildContext context, {
    bool goToCheckout = false,
  }) async {
    final cartProvider = context.read<CartProvider>();
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    // تحديث الواجهة فوريًا قبل أي عملية async
    cartProvider.addToCart(widget.product);

    // إظهار Snackbar سريع
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("تمت الإضافة للسلة!", style: GoogleFonts.cairo()),
        backgroundColor: Colors.black,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 500), // نصف ثانية فقط
      ),
    );

    // الانتقال للدفع إذا طلب المستخدم
    if (goToCheckout) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CheckoutScreen()),
      );
    }

    // تحديث قاعدة البيانات في الخلفية
    if (user != null) {
      try {
        await supabase.from('cart').upsert({
          'user_id': user.id,
          'product_id': widget.product.id,
          'product_name': widget.product.name,
          'price': widget.product.price,
          'image_url': widget.product.image,
          'quantity': 1,
        });
      } catch (e) {
        debugPrint("Sync Error: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(children: [_buildProductImage(), _buildProductInfo()]),
      ),
      bottomNavigationBar: _buildBottomActions(context),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const CircleAvatar(
          backgroundColor: Colors.white70,
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black,
            size: 18,
          ),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        // القلب العلوي مرتبط مباشرة بالمفضلة
        Consumer<DatabaseProvider>(
          builder: (context, dbProvider, _) {
            final supabase = Supabase.instance.client;
            final user = supabase.auth.currentUser;
            final bool isInWishlist = dbProvider.wishlistItems.contains(
              widget.product.id.toString(),
            );

            return IconButton(
              icon: Icon(
                isInWishlist ? Icons.favorite : Icons.favorite_border,
                color: isInWishlist ? Colors.red : Colors.grey,
              ),
              onPressed: () {
                if (user == null) {
                  // المستخدم غير مسجل
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "يرجى تسجيل الدخول لإضافة المنتج للمفضلة",
                        style: GoogleFonts.cairo(),
                      ),
                      backgroundColor: Colors.black,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                } else {
                  // المستخدم مسجل: إضافة/إزالة من المفضلة مباشرة
                  dbProvider.toggleFavorite(widget.product);
                }
              },
            );
          },
        ),

        // أيقونة السلة مع العداد
        Consumer<CartProvider>(
          builder: (context, cart, _) {
            final total = cart.totalPieces;
            return Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const CircleAvatar(
                    backgroundColor: Colors.white70,
                    child: Icon(
                      Icons.shopping_bag_outlined,
                      color: Colors.black,
                      size: 20,
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MainScreen(initialIndex: 2),
                      ),
                    );
                  },
                ),
                if (total > 0)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '$total',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildProductImage() {
    return Hero(
      tag: 'product_image_${widget.product.id}',
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.45,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: CachedNetworkImage(
            imageUrl: widget.product.image,
            fit: BoxFit.contain,
            placeholder: (context, url) => Shimmer.fromColors(
              baseColor: Colors.grey[200]!,
              highlightColor: Colors.grey[100]!,
              child: Container(color: Colors.white),
            ),
            errorWidget: (context, url, error) =>
                const Icon(Icons.broken_image_outlined, size: 50),
          ),
        ),
      ),
    );
  }

  Widget _buildProductInfo() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.product.name.toUpperCase(),
                  style: GoogleFonts.montserrat(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                "${widget.product.price} EGP",
                style: GoogleFonts.montserrat(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            "DESCRIPTION",
            style: GoogleFonts.montserrat(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            widget.product.description,
            style: GoogleFonts.cairo(
              fontSize: 15,
              color: Colors.grey[700],
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 55),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: () => _handleAddToCart(context),
              icon: const Icon(Icons.add_shopping_cart, size: 20),
              label: Text(
                'أضف للسلة',
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 55),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: () => _handleAddToCart(context, goToCheckout: true),
              child: Text(
                'الشراء الآن',
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
