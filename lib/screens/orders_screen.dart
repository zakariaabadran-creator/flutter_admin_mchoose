import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "طلباتي",
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: Text("لا توجد طلبات حالياً", style: GoogleFonts.cairo()),
      ),
    );
  }
}
