import 'package:flutter/material.dart';

class TrackingScreen extends StatelessWidget {
  final int? orderId;
  const TrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تتبع طلبي")),
      body: Center(
        child: Text(
          orderId != null
              ? "جاري تتبع الطلب رقم: $orderId"
              : "لا يوجد طلب لتتبعه.",
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
