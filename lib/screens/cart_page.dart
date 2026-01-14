// ignore_for_file: curly_braces_in_flow_control_structures, use_build_context_synchronously, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'checkout_screen.dart';

// --- أولاً: دالة الإضافة (مستقلة وتستدعى فقط عند الضغط) ---
Future<void> addToCart(BuildContext context, dynamic product) async {
  final supabase = Supabase.instance.client;
  final user = supabase.auth.currentUser;

  if (user == null) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("يرجى تسجيل الدخول أولاً")));
    return;
  }

  try {
    final existingData = await supabase
        .from('cart')
        .select()
        .eq('user_id', user.id)
        .eq('product_id', product['id'])
        .maybeSingle();

    if (existingData != null) {
      int currentQty = int.parse(existingData['quantity'].toString());
      await supabase
          .from('cart')
          .update({'quantity': currentQty + 1})
          .eq('id', existingData['id']);
    } else {
      await supabase.from('cart').insert({
        'user_id': user.id,
        'product_id': product['id'],
        'product_name': product['name'],
        'price': product['price'],
        'image_url': product['image'],
        'quantity': 1,
      });
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "تمت الإضافة للسلة بنجاح",
            style: GoogleFonts.cairo(color: Colors.white),
          ),
          backgroundColor: Colors.green,
          duration: const Duration(milliseconds: 800),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  } catch (e) {
    debugPrint("خطأ في إضافة السلة: $e");
  }
}

// --- ثانياً: شاشة السلة ---
class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final supabase = Supabase.instance.client;
  final double shippingFee = 50.0;
  bool _isProcessing = false;

  Future<void> _updateQuantity(
    String cartId,
    int currentQty,
    bool isIncrement,
  ) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    try {
      int newQty = isIncrement ? currentQty + 1 : currentQty - 1;
      if (newQty > 0) {
        await supabase
            .from('cart')
            .update({'quantity': newQty})
            .eq('id', cartId);
      } else {
        await _removeItem(cartId);
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _removeItem(String cartId) async {
    await supabase.from('cart').delete().eq('id', cartId);
    if (mounted) setState(() {});
  }

  Future<void> _clearAllCart() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    bool? confirm = await showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(
          "تنبيه",
          textAlign: TextAlign.right,
          style: GoogleFonts.cairo(),
        ),
        content: Text(
          "هل تريد مسح جميع المنتجات من السلة؟",
          textAlign: TextAlign.right,
          style: GoogleFonts.cairo(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text("إلغاء"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text("نعم، امسح"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await supabase.from('cart').delete().eq('user_id', user.id);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          "حقيبة التسوق",
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0.5,
        actions: [
          if (user != null)
            IconButton(
              icon: const Icon(
                Icons.delete_sweep_outlined,
                color: Colors.redAccent,
              ),
              onPressed: _clearAllCart,
            ),
        ],
      ),
      body: user == null
          ? _buildEmptyCart(context)
          : StreamBuilder<List<Map<String, dynamic>>>(
              stream: supabase
                  .from('cart')
                  .stream(primaryKey: ['id'])
                  .eq('user_id', user.id)
                  .order('id', ascending: true),
              builder: (context, snapshot) {
                if (snapshot.hasError)
                  return const Center(child: Text("حدث خطأ ما"));
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final cartItems = snapshot.data ?? [];
                if (cartItems.isEmpty) return _buildEmptyCart(context);

                double subtotal = 0;
                for (var item in cartItems) {
                  subtotal +=
                      (double.parse(item['price'].toString()) *
                      int.parse(item['quantity'].toString()));
                }

                return Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: cartItems.length,
                        itemBuilder: (context, index) {
                          final item = cartItems[index];
                          return Dismissible(
                            key: ValueKey(item['id']),
                            direction: DismissDirection.endToStart,
                            background: _buildDeleteBackground(),
                            onDismissed: (_) => _removeItem(item['id']),
                            child: _buildCartItem(item),
                          );
                        },
                      ),
                    ),
                    _buildCheckoutSection(subtotal, subtotal + shippingFee),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildCartItem(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Row(
        children: [
          Column(
            children: [
              _qtyButton(
                Icons.add,
                () => _updateQuantity(item['id'], item['quantity'], true),
              ),
              Text(
                "${item['quantity']}",
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
              ),
              _qtyButton(
                Icons.remove,
                () => _updateQuantity(item['id'], item['quantity'], false),
              ),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item['product_name'] ?? '',
                  style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                ),
                Text(
                  "${item['price']} ج.م",
                  style: TextStyle(
                    color: Colors.orange[900],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CachedNetworkImage(
              imageUrl: item['image_url'] ?? '',
              width: 70,
              height: 70,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(color: Colors.grey[200]),
              errorWidget: (context, url, error) =>
                  const Icon(Icons.image_not_supported),
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) => IconButton(
    onPressed: _isProcessing ? null : onTap,
    icon: Icon(icon, size: 20, color: Colors.blueGrey),
  );

  Widget _buildDeleteBackground() => Container(
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.only(right: 20),
    color: Colors.red[100],
    child: const Icon(Icons.delete, color: Colors.red),
  );

  Widget _buildEmptyCart(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.shopping_cart_outlined, size: 70, color: Colors.grey),
        const SizedBox(height: 10),
        Text("سلتك فارغة تماماً", style: GoogleFonts.cairo(fontSize: 16)),
      ],
    ),
  );

  Widget _buildCheckoutSection(double subtotal, double total) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _priceRow("المجموع", "${subtotal.toStringAsFixed(2)} ج.م"),
          _priceRow("التوصيل", "${shippingFee.toStringAsFixed(2)} ج.م"),
          const Divider(),
          _priceRow(
            "الإجمالي الكلي",
            "${total.toStringAsFixed(2)} ج.م",
            isTotal: true,
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: subtotal > 0
                  ? () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (c) => const CheckoutScreen()),
                    )
                  : null,
              child: Text(
                "إتمام عملية الشراء",
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool isTotal = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              value,
              style: GoogleFonts.cairo(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                fontSize: isTotal ? 18 : 14,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.cairo(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      );
}
