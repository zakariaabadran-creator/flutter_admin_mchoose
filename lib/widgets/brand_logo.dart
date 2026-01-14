import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BrandLogo extends StatelessWidget {
  final double fontSize;

  const BrandLogo({
    super.key,
    this.fontSize = 14,
  }); // حجم الخط افتراضياً صغير وشيك

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ), // تقليل الحشو لتصغير المستطيل
      decoration: BoxDecoration(
        color: Colors.black, // خلفية سوداء بالكامل
        borderRadius: BorderRadius.circular(
          4,
        ), // زوايا حادة قليلاً لتعطي مظهر رسمي
      ),
      child: Text(
        "MCHOOSE",
        style: GoogleFonts.inter(
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          letterSpacing: 2, // مسافة بين الحروف تعطي فخامة
          color: Colors.white, // النص أبيض داخل المستطيل الأسود
        ),
      ),
    );
  }
}
