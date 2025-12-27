import 'package:flutter/material.dart';
import 'cart_manager.dart';
import '../models/order_model.dart';
import '../repositories/order_repository.dart';
import '../repositories/product_repository.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // Các thông tin cho Form đặt hàng
  final _addressController = TextEditingController(text: "Số 1 Võ Văn Ngân, Thủ Đức");
  String _paymentMethod = "Tiền mặt (COD)";
  final double _shippingFee = 30000.0; // Phí ship cố định

  // Hàm xử lý khi nhấn nút Đặt hàng cuối cùng
  void _processOrder() async {
    // 1. Hiển thị loading overlay
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator())
    );

    try {
      final order = OrderModel(
        orderId: "",
        customerId: "2351060485", // Mã sinh viên của bạn
        items: List.from(CartManager.items),
        shippingFee: _shippingFee,
        total: CartManager.total + _shippingFee,
        orderDate: DateTime.now(),
        shippingAddress: _addressController.text,
        status: "pending",
        paymentMethod: _paymentMethod,
        paymentStatus: "pending",
      );

      // 2. Gọi createOrder() từ repository để lưu vào Firestore
      await OrderRepository().createOrder(order);

      // 3. Xóa giỏ hàng tạm thời sau khi thành công
      CartManager.items.clear();

      if (!mounted) return;
      Navigator.pop(context); // Đóng Loading
      Navigator.pop(context); // Đóng BottomSheet

      _showSnackBar("✅ Đặt hàng thành công!", Colors.green);
      Navigator.pop(context); // Quay lại màn hình chính
    } catch (e) {
      Navigator.pop(context); // Đóng Loading
      _showSnackBar("❌ Lỗi đặt hàng: $e", Colors.red);
    }
  }

  // 4. Form chọn địa chỉ và thanh toán (Phần 4.3 - 3 điểm)
  void _showOrderBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20, right: 20, top: 20
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("THÔNG TIN THANH TOÁN", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            TextField(
              controller: _addressController,
              decoration: const InputDecoration(labelText: "Địa chỉ giao hàng", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),
            const Text("Phương thức thanh toán:", style: TextStyle(fontWeight: FontWeight.bold)),
            DropdownButton<String>(
              value: _paymentMethod,
              isExpanded: true,
              items: ["Tiền mặt (COD)", "Chuyển khoản", "Ví điện tử"]
                  .map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (v) => setState(() => _paymentMethod = v!),
            ),
            const Divider(),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Tiền hàng:"), Text("${CartManager.total.toStringAsFixed(0)} đ")]),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Phí vận chuyển:"), Text("30.000 đ")]),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text("TỔNG CỘNG:", style: TextStyle(fontWeight: FontWeight.bold)),
              Text("${(CartManager.total + _shippingFee).toStringAsFixed(0)} đ",
                  style: const TextStyle(fontSize: 20, color: Colors.red, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _processOrder,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                child: const Text("XÁC NHẬN THANH TOÁN"),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Giỏ hàng - 2351060485"), // MSSV Bắt buộc
        centerTitle: true,
      ),
      body: CartManager.items.isEmpty
          ? const Center(child: Text("Giỏ hàng của bạn đang trống!"))
          : ListView.builder(
        itemCount: CartManager.items.length,
        itemBuilder: (context, i) {
          final item = CartManager.items[i];
          return ListTile(
            leading: const Icon(Icons.shopping_bag_outlined, color: Colors.blue),
            title: Text(item.productName, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("${item.price.toStringAsFixed(0)} đ"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Nút GIẢM số lượng và TĂNG lại stock trên Firestore
                IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () async {
                      final productId = CartManager.items[i].productId;
                      setState(() => CartManager.decrementQuantity(i));
                      await ProductRepository().updateStock(productId, 1); // Hoàn 1 stock
                    }
                ),
                Text("${item.quantity}", style: const TextStyle(fontSize: 16)),
                // Nút TĂNG số lượng và GIẢM stock trên Firestore
                IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () async {
                      final productId = CartManager.items[i].productId;
                      setState(() => CartManager.incrementQuantity(i));
                      await ProductRepository().updateStock(productId, -1); // Giảm 1 stock
                    }
                ),
                // Nút XÓA hoàn toàn món hàng và hoàn trả stock
                IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () async {
                      final productId = item.productId;
                      final int qtyInCart = item.quantity;
                      setState(() => CartManager.removeFromCart(i));
                      await ProductRepository().updateStock(productId, qtyInCart); // Hoàn trả đủ stock
                    }
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, -2))]
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Tạm tính:", style: TextStyle(fontSize: 16)),
                Text("${CartManager.total.toStringAsFixed(0)} đ", style: const TextStyle(fontSize: 16)),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: CartManager.items.isEmpty ? null : _showOrderBottomSheet,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                child: const Text("TIẾN HÀNH ĐẶT HÀNG", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}