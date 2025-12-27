import 'package:flutter/material.dart';
import 'cart_manager.dart';
import '../models/order_model.dart';
import '../repositories/order_repository.dart';

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key});

  void _placeOrder(BuildContext context) async {
    final order = OrderModel(
      orderId: "",
      customerId: "2351060485", // Lấy từ phiên đăng nhập
      items: List.from(CartManager.items),
      shippingFee: 30000.0,
      total: CartManager.total + 30000.0,
      orderDate: DateTime.now(),
      shippingAddress: "Số 1 Võ Văn Ngân, Thủ Đức",
      status: "pending",
      paymentMethod: "cash",
      paymentStatus: "pending",
    );

    try {
      await OrderRepository().createOrder(order);
      CartManager.items.clear();
      if (!context.mounted) return;

      // Thông báo và quay về màn hình chính
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ Đã đặt hàng thành công!")));
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("❌ Lỗi: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Xác nhận - 2351060485")), // MSSV
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("TÓM TẮT ĐƠN HÀNG", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: CartManager.items.length,
                itemBuilder: (context, i) => ListTile(
                  title: Text(CartManager.items[i].productName),
                  trailing: Text("x${CartManager.items[i].quantity}"),
                ),
              ),
            ),
            const Divider(),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Tiền hàng:"), Text("${CartManager.total.toStringAsFixed(0)} đ")]),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Phí ship:"), Text("30.000 đ")]),
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("TỔNG CỘNG:", style: TextStyle(fontWeight: FontWeight.bold)), Text("${(CartManager.total + 30000).toStringAsFixed(0)} đ", style: const TextStyle(fontSize: 20, color: Colors.red, fontWeight: FontWeight.bold))]),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(onPressed: () => _placeOrder(context), child: const Text("XÁC NHẬN ĐẶT HÀNG")),
            ),
          ],
        ),
      ),
    );
  }
}