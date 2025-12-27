import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../repositories/product_repository.dart';
import 'cart_manager.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final ProductRepository _repo = ProductRepository();

    return Scaffold(
      appBar: AppBar(
        // Yêu cầu bắt buộc: Tiêu đề chứa MSSV
        title: Text("${product.name} - 2351060485"),
        centerTitle: true,
      ),
      // Sử dụng StreamBuilder để theo dõi số lượng tồn kho Real-time của riêng sản phẩm này
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('products').doc(product.productId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("Lỗi tải dữ liệu"));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          // Lấy dữ liệu mới nhất từ Firestore để hiển thị số lượng kho chuẩn xác nhất
          final data = snapshot.data!.data() as Map<String, dynamic>;
          final currentProduct = Product.fromMap(data, snapshot.data!.id);

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Hình ảnh sản phẩm
                Image.network(
                  currentProduct.imageUrl,
                  width: double.infinity,
                  height: 300,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 300),
                ),

                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 2. Thông tin cơ bản
                      Text(currentProduct.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text(
                          "${currentProduct.price.toStringAsFixed(0)} đ",
                          style: const TextStyle(fontSize: 22, color: Colors.red, fontWeight: FontWeight.bold)
                      ),
                      const SizedBox(height: 15),

                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 20),
                          Text(" ${currentProduct.rating} | ${currentProduct.reviewCount} đánh giá"),
                          const Spacer(),
                          Chip(label: Text(currentProduct.category)),
                        ],
                      ),

                      const Divider(height: 40),

                      // 3. Mô tả
                      const Text("Mô tả sản phẩm:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Text(currentProduct.description, style: const TextStyle(fontSize: 16, color: Colors.black87)),

                      const SizedBox(height: 30),

                      // 4. HIỂN THỊ SỐ LƯỢNG CÒN LẠI (Cập nhật Real-time)
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: currentProduct.stock > 0 ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              currentProduct.stock > 0 ? Icons.inventory_2_outlined : Icons.block,
                              color: currentProduct.stock > 0 ? Colors.green : Colors.red,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              currentProduct.stock > 0
                                  ? "Số lượng còn lại trong kho: ${currentProduct.stock}"
                                  : "Hiện tại đã hết hàng",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: currentProduct.stock > 0 ? Colors.green : Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),

                      // 5. NÚT THÊM VÀO GIỎ HÀNG + GIẢM KHO FIRESTORE LẬP TỨC
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: currentProduct.stock > 0 ? () async {
                            // Bước 1: Thêm vào giỏ local
                            CartManager.addToCart(currentProduct);

                            // Bước 2: GIẢM 1 STOCK TRÊN FIRESTORE NGAY LẬP TỨC
                            await _repo.updateStock(currentProduct.productId, -1);

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Đã thêm vào giỏ hàng và cập nhật kho!"),
                                  backgroundColor: Colors.green,
                                  duration: Duration(milliseconds: 700),
                                ),
                              );
                            }
                          } : null, // Vô hiệu hóa nút nếu hết hàng
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                          child: Text(
                            currentProduct.stock > 0 ? "THÊM VÀO GIỎ HÀNG" : "HẾT HÀNG",
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}