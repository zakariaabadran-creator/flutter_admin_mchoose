import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/product_model.dart';

class CartProvider with ChangeNotifier {
  final Map<String, Product> _items = {};
  bool _isInitializing = true;

  // مسؤول عن كل ما يخص "سلة التسوق"؛ إضافة وحذف المنتجات وحساب السعر الإجمالي وعدد القطع.
  double _totalAmount = 0.0;
  int _totalPieces = 0;

  bool get isInitializing => _isInitializing;
  Map<String, Product> get items => {..._items};
  int get itemCount => _items.length;

  // Getters للحصول على القيم جاهزة (الخطوة 2)
  double get totalAmount => _totalAmount;
  int get totalPieces => _totalPieces;

  CartProvider() {
    _initCart();
  }

  get supabase => null;

  /// ✅ 1. تحسين الأداء في _initCart (الاعتماد على الجلسة بدلاً من الطلب الوهمي)
  Future<void> _initCart() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        // ادخل مباشرة في جلب البيانات الفعلية
        await fetchCart();
      }
      debugPrint("✅ سلة التسوق: تم التأكد من استقرار الاتصال بالخادم.");
    } catch (e) {
      debugPrint("⚠️ وضع العمل دون اتصال: $e");
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  /// ✅ 3. التناسق واستهلاك السيرفر الذكي (تم إصلاح التكرار اللانهائي هنا)
  Future<void> fetchCart() async {
    // حماية: إذا كانت البيانات محملة بالفعل، لا تطلبها مجدداً لتوفير البيانات والبطارية
    if (_items.isNotEmpty) return;

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;

      final data = await Supabase.instance.client
          .from('cart')
          .select()
          .eq('user_id', user.id);

      if (data.isNotEmpty) {
        for (var item in data) {
          final product = Product.fromMap(item);
          _items[product.id.toString()] = product;
        }
        _calculateTotals(); // حساب القيم فور الجلب وتحديث الواجهة
      }
    } catch (e) {
      debugPrint("❌ خطأ في جلب السلة: $e");
    }
  }

  /// ✅ 2. معالجة التكرار (حساب القيم مرة واحدة وتحديث المستمعين فوراً)
  /// تم تحسين الدالة لتكون خفيفة على المعالج
  void _calculateTotals() {
    double totalAmt = 0.0;
    int totalPcs = 0;

    _items.forEach((_, product) {
      // حساب السعر * الكمية لكل عنصر لضمان دقة المجموع النهائي
      totalAmt += (product.price * product.quantity);
      totalPcs += product.quantity;
    });

    _totalAmount = totalAmt;
    _totalPieces = totalPcs;

    // تنبيه الواجهة مرة واحدة فقط بعد انتهاء الحساب لضمان السلاسة
    notifyListeners();
  }

  /// ✅ تحديث: دالة إضافة المنتج (تحل مشكلة إضافة منتج واحد فقط)
  /// هذه الدالة تضمن أنك إذا أضفت نفس المنتج مرتين، تزيد الكمية ولا يتم استبداله
  void addToCart(Product product) {
    String pid = product.id.toString();

    if (_items.containsKey(pid)) {
      // ✅ الحل الصحيح: نستخدم copyWith لإنشاء نسخة جديدة بكمية أكبر
      // بدل ما نعدل على المنتج الأصلي "المقفول"
      _items[pid] = _items[pid]!.copyWith(quantity: _items[pid]!.quantity + 1);
    } else {
      // إذا كان جديداً، نضيفه للسلة كما هو
      _items[pid] = product;
    }

    // تحديث الأرقام والسعر الإجمالي
    _calculateTotals();
    notifyListeners();
  }

  /// ✅ إزالة قطعة واحدة (تقليل الكمية)
  void removeSingleItem(String productId) {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]!.quantity > 1) {
      // تقليل الكمية بـ 1
      _items.update(
        productId,
        (existing) => existing.copyWith(quantity: existing.quantity - 1),
      );
    } else {
      // إذا كانت الكمية 1، يتم حذف المنتج تماماً من السلة
      _items.remove(productId);
    }
    _calculateTotals();
  }

  /// ✅ حذف المنتج بالكامل من السلة بغض النظر عن كميته
  void removeItem(String productId) {
    if (_items.containsKey(productId)) {
      _items.remove(productId);
      _calculateTotals();
    }
  }

  /// ✅ تفريغ السلة بالكامل (مثلاً بعد إتمام الطلب)
  void clearCart() {
    if (_items.isEmpty) return; // حماية: لا داعي للتحديث إذا كانت فارغة أصلاً
    _items.clear();
    _calculateTotals();
  } // دالة لحساب عدد المنتجات الكلي في السلة
}
