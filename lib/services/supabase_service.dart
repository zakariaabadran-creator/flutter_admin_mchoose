import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product_model.dart';

class SupabaseService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // --- 1. جلب قائمة الأقسام ---
  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      final response = await _supabase
          .from('categories')
          .select('id, name')
          .order('name');
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error fetching categories: $e');
      return [];
    }
  }

  // --- 2. رفع الصورة (Storage) ---
  // تم تغيير النوع إلى dynamic لدعم الموبايل والويب
  Future<String?> uploadProductImage(dynamic imageFile, String fileName) async {
    try {
      final String path = 'products/$fileName';

      if (kIsWeb) {
        // إذا كان المتصفح نستخدم الـ Bytes
        await _supabase.storage
            .from('product_images')
            .uploadBinary(
              path,
              imageFile, // هنا يجب أن يكون من نوع Uint8List في الويب
              fileOptions: const FileOptions(upsert: true),
            );
      } else {
        // إذا كان موبايل نستخدم الملف العادي
        await _supabase.storage
            .from('product_images')
            .upload(
              path,
              imageFile as File,
              fileOptions: const FileOptions(upsert: true),
            );
      }

      return _supabase.storage.from('product_images').getPublicUrl(path);
    } catch (e) {
      debugPrint('Error uploading image: $e');
      return null;
    }
  }

  // --- 3. إضافة منتج جديد ---
  Future<bool> addProduct(Product product, dynamic imageFile) async {
    try {
      final String fileName = 'img_${DateTime.now().millisecondsSinceEpoch}';
      final String? uploadedUrl = await uploadProductImage(imageFile, fileName);

      if (uploadedUrl == null) return false;

      final productData = product.toMap();
      productData['image_url'] = uploadedUrl;

      // تأكد من إزالة id تماماً ليقوم Supabase بإنشائه
      productData.remove('id');

      await _supabase.from('products').insert(productData);
      return true;
    } catch (e) {
      debugPrint('Error adding product: $e');
      return false;
    }
  }

  // --- 4. تحديث منتج موجود ---
  Future<bool> updateProduct(Product product, dynamic imageFile) async {
    try {
      String? finalImageUrl = product.image;

      if (imageFile != null) {
        final String fileName = 'img_${DateTime.now().millisecondsSinceEpoch}';
        final String? uploadedUrl = await uploadProductImage(
          imageFile,
          fileName,
        );
        if (uploadedUrl != null) finalImageUrl = uploadedUrl;
      }

      final productData = product.toMap();
      productData['image_url'] = finalImageUrl;

      // نحتفظ بـ id في متغير ثم نحذفه من البيانات المرسلة للتحديث
      final productId = product.id;
      productData.remove('id');

      await _supabase.from('products').update(productData).eq('id', productId);
      return true;
    } catch (e) {
      debugPrint('Error updating product: $e');
      return false;
    }
  }

  // --- 5. حذف منتج ---
  // تأكد أن نوع الـ productId يطابق النوع في قاعدة البيانات (غالباً int أو String)
  Future<bool> deleteProduct(dynamic productId) async {
    try {
      await _supabase.from('products').delete().eq('id', productId);
      return true;
    } catch (e) {
      debugPrint('Error deleting product: $e');
      return false;
    }
  }
}
