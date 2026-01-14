import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../providers/cart_provider.dart';
import '../providers/database_provider.dart';
import '../widgets/brand_logo.dart';
import '../widgets/product_card.dart';
import 'checkout_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;
  const MainScreen({super.key, required this.initialIndex});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late final List<Widget> pages = [
    const MainGridContent(),
    const FavoritesScreen(),
    const CheckoutScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        final db = Provider.of<DatabaseProvider>(context, listen: false);
        db.fetchCategories();
        db.fetchAllProducts();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: buildAppBar(context),
      drawer: buildDrawer(),
      body: pages[_currentIndex],
      bottomNavigationBar: buildBottomNav(),
    );
  }

  PreferredSizeWidget buildAppBar(BuildContext context) => AppBar(
    backgroundColor: Colors.white,
    elevation: 0,
    centerTitle: true,
    title: const BrandLogo(),
    leading: IconButton(
      icon: const Icon(Icons.menu, color: Colors.black, size: 28),
      onPressed: () => _scaffoldKey.currentState?.openDrawer(),
    ),
    actions: [
      _cartBadge(onTap: () => setState(() => _currentIndex = 2)),
      const SizedBox(width: 10),
    ],
  );

  Widget buildBottomNav() => BottomNavigationBar(
    currentIndex: _currentIndex,
    onTap: (i) => setState(() => _currentIndex = i),
    selectedItemColor: Colors.black,
    unselectedItemColor: Colors.grey.shade400,
    type: BottomNavigationBarType.fixed,
    items: const [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: 'SHOP'),
      BottomNavigationBarItem(
        icon: Icon(Icons.favorite_outline_rounded),
        label: 'SAVED',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.shopping_bag_outlined),
        label: 'BAG',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.person_outline_rounded),
        label: 'PROFILE',
      ),
    ],
  );

  Widget _cartBadge({required VoidCallback onTap}) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return GestureDetector(
          onTap: onTap,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Icons.shopping_bag_outlined,
                  color: Colors.black,
                  size: 26,
                ),
                if (cart.totalPieces > 0)
                  Positioned(
                    right: 0,
                    top: 5,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '${cart.totalPieces}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 50),
            child: Center(child: BrandLogo()),
          ),
          const SizedBox(height: 20),
          const Divider(),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(
                  Icons.local_shipping_outlined,
                  "تتبع الطلب",
                  () => Navigator.pop(context),
                ),
                _buildDrawerItem(
                  Icons.location_on_outlined,
                  "العناوين",
                  () => Navigator.pop(context),
                ),
                _buildDrawerItem(
                  Icons.settings_outlined,
                  "الإعدادات",
                  () => Navigator.pop(context),
                ),
                _buildDrawerItem(
                  Icons.support_agent_outlined,
                  "الدعم والمساعدة",
                  () => Navigator.pop(context),
                ),
                const Divider(),
                _buildDrawerItem(
                  Icons.info_outline,
                  "حول التطبيق",
                  () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
  return ListTile(
    leading: Icon(icon, color: Colors.black),
    title: Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
    onTap: onTap,
  );
}

class MainGridContent extends StatefulWidget {
  const MainGridContent({super.key});

  @override
  State<MainGridContent> createState() => _MainGridContentState();
}

class _MainGridContentState extends State<MainGridContent> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseProvider>();
    final categories = db.categories;
    final allProducts = db.allProducts;

    List<Map<String, dynamic>> filteredProducts = allProducts
        .where(
          (p) =>
              p['name'].toString().toLowerCase().contains(query.toLowerCase()),
        )
        .toList();

    return Column(
      children: [
        // شريط البحث
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            onChanged: (v) => setState(() => query = v),
            decoration: InputDecoration(
              hintText: "Search fragrance...",
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),

        // الأقسام أفقياً
        SizedBox(
          height: 120,
          child: categories.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    final catName = cat['name'] ?? 'General';
                    final catId = cat['id'].toString();
                    final isSelected = db.selectedCategory == catName;

                    return GestureDetector(
                      onTap: () {
                        db.selectCategory(catName);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CategoryProductsScreen(
                              categoryName: catName,
                              categoryId: catId,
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
                                color: isSelected
                                    ? Colors.black
                                    : Colors.grey[100],
                                boxShadow: [
                                  if (isSelected)
                                    const BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 8,
                                    ),
                                ],
                              ),
                              child: const Icon(
                                Icons.category,
                                color: Colors.black54,
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              catName,
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isSelected
                                    ? Colors.black
                                    : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),

        // شبكة المنتجات
        Expanded(
          child: filteredProducts.isEmpty
              ? const Center(child: Text("لا توجد منتجات حالياً"))
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.55,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 15,
                  ),
                  itemCount: filteredProducts.length,
                  itemBuilder: (context, index) {
                    final product = Product.fromMap(filteredProducts[index]);
                    return ProductCard(product: product);
                  },
                ),
        ),
      ],
    );
  }
}

// صفحة القسم عند الضغط على أي قسم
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
    final products = (db.allProducts)
        .where((p) => p['categoryId'].toString() == categoryId)
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text(
          categoryName,
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
        ),
      ),
      body: products.isEmpty
          ? const Center(child: Text("لا توجد منتجات حالياً"))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.55,
                crossAxisSpacing: 8,
                mainAxisSpacing: 15,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = Product.fromMap(products[index]);
                return ProductCard(product: product);
              },
            ),
    );
  }
}
