import 'package:flutter/material.dart';
import '../repositories/product_repository.dart';
import '../models/product_model.dart';
import 'cart_screen.dart';
import 'cart_manager.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ProductRepository _repo = ProductRepository();

  // Các trạng thái để lọc và tìm kiếm
  String _searchQuery = "";
  String _selectedCategory = "Tất cả";
  double _minPrice = 0;
  double _maxPrice = double.infinity;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Tiêu đề bắt buộc có MSSV
        title: const Text("Sản phẩm - 2351060485"),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartScreen())
            ),
          )
        ],
      ),
      body: Column(
        children: [
          // 1. THANH TÌM KIẾM VÀ BỘ LỌC (Phần 4.2.2)
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: "Tìm sản phẩm...",
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // Dropdown lọc theo Category
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        decoration: const InputDecoration(
                            labelText: "Danh mục",
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 10)
                        ),
                        items: ["Tất cả", "Food", "Electronics", "Clothing"]
                            .map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                        onChanged: (v) => setState(() => _selectedCategory = v!),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Nút mở Dialog lọc giá
                    ElevatedButton(
                      onPressed: _showPriceFilterDialog,
                      child: const Text("Lọc giá"),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 2. DANH SÁCH SẢN PHẨM REAL-TIME (Phần 4.2.1)
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: _repo.getProductsStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return const Center(child: Text("Lỗi tải dữ liệu"));
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                // Logic lọc danh sách tại local
                final filteredList = snapshot.data!.where((p) {
                  final matchesSearch = p.name.toLowerCase().contains(_searchQuery);
                  final matchesCat = _selectedCategory == "Tất cả" || p.category == _selectedCategory;
                  final matchesPrice = p.price >= _minPrice && p.price <= _maxPrice;
                  return matchesSearch && matchesCat && matchesPrice;
                }).toList();

                if (filteredList.isEmpty) return const Center(child: Text("Không có sản phẩm phù hợp"));

                return GridView.builder(
                  padding: const EdgeInsets.all(10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.65,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10
                  ),
                  itemCount: filteredList.length,
                  itemBuilder: (context, i) {
                    final p = filteredList[i];
                    return _buildProductItem(p);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget thẻ sản phẩm (GridView item)
  Widget _buildProductItem(Product p) {
    return GestureDetector(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p))
      ),
      child: Card(
        elevation: 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ảnh và Badge "Hết hàng"
            Stack(
              children: [
                Image.network(
                  p.imageUrl,
                  height: 130,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 130),
                ),
                if (p.stock <= 0)
                  Container(
                    color: Colors.red.withOpacity(0.8),
                    padding: const EdgeInsets.all(4),
                    child: const Text("HẾT HÀNG", style: TextStyle(color: Colors.white, fontSize: 10)),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text("${p.price.toStringAsFixed(0)} đ", style: const TextStyle(color: Colors.red)),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      Text(" ${p.rating}", style: const TextStyle(fontSize: 12)),
                      const Spacer(),
                      Text("Còn: ${p.stock}", style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Nút "Thêm" - Trừ kho Firestore ngay lập tức
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: p.stock > 0 ? () async {
                        CartManager.addToCart(p); // Thêm vào giỏ local
                        await _repo.updateStock(p.productId, -1); // Giảm 1 trên Firestore
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Đã thêm vào giỏ hàng!"), duration: Duration(milliseconds: 500)),
                          );
                        }
                      } : null,
                      child: const Text("THÊM"),
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Dialog nhập giá Min - Max
  void _showPriceFilterDialog() {
    double tempMin = _minPrice;
    double tempMax = _maxPrice == double.infinity ? 0 : _maxPrice;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Lọc theo giá"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: "Giá tối thiểu"),
              keyboardType: TextInputType.number,
              onChanged: (v) => tempMin = double.tryParse(v) ?? 0,
            ),
            TextField(
              decoration: const InputDecoration(labelText: "Giá tối đa"),
              keyboardType: TextInputType.number,
              onChanged: (v) => tempMax = double.tryParse(v) ?? double.infinity,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy")),
          ElevatedButton(
              onPressed: () {
                setState(() {
                  _minPrice = tempMin;
                  _maxPrice = tempMax == 0 ? double.infinity : tempMax;
                });
                Navigator.pop(context);
              },
              child: const Text("Áp dụng")
          ),
        ],
      ),
    );
  }
}