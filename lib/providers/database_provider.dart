import 'package:flutter/foundation.dart'
    show
        listEquals; // سيقوم بجلب الدالة المطلوبة فقط ويحل التعارضورية لاستخدام listEquals
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/product_model.dart';

class DatabaseProvider with ChangeNotifier {
  String _selectedCategory = 'الكل'; // القيمة الافتراضية
  String get selectedCategory => _selectedCategory; // تعريف الـ getter الناقص

  void filterByCategory(String categoryName) {
    // 1. فحص ذكي: لو القسم الجديد هو نفسه القديم، اخرج فوراً ولا تفعل شيئاً
    if (_selectedCategory == categoryName) return;

    // 2. تحديث القيمة
    _selectedCategory = categoryName;

    // 3. طباعة للتأكد في الـ Debug Console (اختياري)
    debugPrint("🧹 تم تنظيف الذاكرة وتغيير القسم إلى: $categoryName");

    // 4. تحديث الشاشة فقط عند الحاجة الحقيقية
    notifyListeners();
  }

  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> get categories => _categories;

  // 2. دالة تذهب لـ Supabase وتجلب الأقسام
  /// ✅ جلب الأقسام مع إدارة حالة التحميل (Loading State)
  Future<void> fetchCategories() async {
    // 1. تفعيل وضع التحميل وإخطار الواجهة
    _isLoading = true;
    notifyListeners();

    try {
      // 2. طلب البيانات من Supabase
      final data =
          await _supabase // استخدمنا المتغير المعرف مسبقاً في الكلاس
              .from('categories')
              .select('id, name, image_url')
              .order('name');

      // 3. تخزين البيانات في القائمة
      _categories = List<Map<String, dynamic>>.from(data);

      debugPrint("📂 تم جلب ${_categories.length} قسم بنجاح.");
    } catch (e) {
      // 4. معالجة الخطأ في حالة فشل الاتصال
      debugPrint("❌ خطأ في جلب الأقسام: $e");
    } finally {
      // 5. إيقاف وضع التحميل دائماً (سواء نجح الطلب أو فشل)
      _isLoading = false;
      notifyListeners();
    }
  }

  final _supabase = Supabase.instance.client;

  final List<String> wishlistItems = [];
  List<Map<String, dynamic>> allProducts = [];

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int totalOrders = 0;
  int inventoryCount = 0;
  double totalSales = 0.0;

  get products => null;

  /// ✅ جلب المفضلة مع التحقق من عدم تكرار البيانات (Logical Check)
  Future<void> fetchWishlist() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      // لا نضع _isLoading هنا إذا كنا نريد جلبها في الخلفية بدون تعطيل الشاشة
      final data = await _supabase
          .from('wishlist')
          .select('product_id')
          .eq('user_id', user.id);

      List<String> newIds = List<String>.from(
        data.map((item) => item['product_id'].toString()),
      );

      // 💡 الخطوة الثانية: منع الـ Rebuild اللانهائي (التحقق من التطابق)
      if (listEquals(wishlistItems, newIds)) {
        debugPrint("ℹ️ المفضلة لم تتغير، لا داعي لتحديث الواجهة.");
        return; // توقف هنا ولا تستدعي notifyListeners
      }

      wishlistItems.clear();
      wishlistItems.addAll(newIds);

      debugPrint("✅ تم تحديث قائمة المفضلة: ${wishlistItems.length} منتج");
      notifyListeners();
    } catch (e) {
      debugPrint("❌ خطأ في جلب المفضلة: $e");
    }
  }

  /// ✅ جلب المنتجات (الدالة الأساسية) منفصلة تماماً
  Future<void> fetchProducts() async {
    // 1. منع إعادة جلب المنتجات إذا كانت موجودة مسبقاً في الذاكرة (منع الضجيج)
    if (allProducts.isNotEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      final data = await _supabase
          .from('products')
          .select()
          .order('created_at', ascending: false);

      // تحقق إضافي قبل التحديث لضمان استقرار الـ UI
      if (listEquals(allProducts, data)) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      allProducts = List<Map<String, dynamic>>.from(data);
      inventoryCount = allProducts.length;
      debugPrint("📦 تم جلب المنتجات من السيرفر بنجاح.");
    } catch (e) {
      debugPrint("❌ خطأ في جلب المنتجات: $e");
    } finally {
      _isLoading = false;
      notifyListeners(); // تحديث الواجهة مرة واحدة فقط هنا لضمان الاستقرار
    }
    // 🛑 تم التأكد من عدم وجود استدعاء لـ fetchWishlist() هنا لضمان الفصل التام
  }

  /// ✅ الإحصائيات (جلب المنتجات والطلبات معاً لتقليل الضغط)
  Future<void> fetchDashboardStats() async {
    _isLoading = true;
    notifyListeners();
    try {
      final responses = await Future.wait([
        _supabase.from('products').select(),
        _supabase.from('orders').select(),
      ]);

      final productsData = responses[0] as List<dynamic>;
      final ordersData = responses[1] as List<dynamic>;

      allProducts = List<Map<String, dynamic>>.from(productsData);
      inventoryCount = allProducts.length;

      totalOrders = ordersData.length;
      totalSales = ordersData.fold(
        0.0,
        (sum, item) =>
            sum + (double.tryParse(item['total_price'].toString()) ?? 0.0),
      );

      debugPrint("✅ تم تحديث الإحصائيات والمنتجات بنجاح");
    } catch (error) {
      debugPrint("❌ فشل في الإحصائيات: $error");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// ✅ دالة التبديل (Optimistic Update) - معالجة "Signal 3"
  Future<void> toggleFavorite(Product product) async {
    final String productIdString = product.id.toString();

    // 1. استدعاء المستخدم الحالي عشان نصلح خطأ 'user'
    final user = _supabase.auth.currentUser;
    if (user == null) return; // لو مفيش مستخدم سجل دخول ميعملش حاجة

    // 2. تصحيح اسم القائمة من '_favItems' لـ 'wishlistItems' (حسب صورتك)
    final bool isExist = wishlistItems.contains(productIdString);

    try {
      if (isExist) {
        // الحذف من السيرفر
        await _supabase.from('wishlist').delete().match({
          'user_id': user.id,
          'product_id': product.id,
        });
        wishlistItems.remove(productIdString);
      } else {
        // الإضافة للسيرفر
        await _supabase.from('wishlist').insert({
          'user_id': user.id,
          'product_id': product.id,
        });
        wishlistItems.add(productIdString);
      }
    } catch (e) {
      debugPrint("❌ خطأ في المفضلة: $e");
    }

    notifyListeners();
  }

  void disposeData() {
    allProducts.clear(); // تنظيف قائمة المنتجات
    _categories.clear(); // تنظيف الأقسام
    wishlistItems.clear(); // تنظيف المفضلة
    _selectedCategory = 'الكل';

    debugPrint("🧹 تم تنظيف الذاكرة بنجاح من الـ Provider.");
    // ملاحظة: لا نضع notifyListeners هنا لأن الصفحة يتم تدميرها بالفعل
  }

  /// ✅ النسخة الموحدة والنهائية لجلب المنتجات
  Future<void> fetchAllProducts() async {
    // 1. لا تحمل البيانات إذا كانت موجودة إلا لو كان التحميل قسرياً
    if (allProducts.isNotEmpty && !_isLoading) return;

    _isLoading = true;
    notifyListeners();

    try {
      final data = await _supabase
          .from('products')
          .select()
          .order('created_at', ascending: false);

      // 2. تحديث فقط إذا تغيرت البيانات
      if (!listEquals(allProducts, data)) {
        allProducts = List<Map<String, dynamic>>.from(data);
        inventoryCount = allProducts.length;
        debugPrint("📦 تم تحديث المنتجات: ${allProducts.length}");
      }
    } catch (e) {
      debugPrint("❌ خطأ المنتجات: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectCategory(String categoryName) {}
} // إغلاق كلاس DatabaseProvider
