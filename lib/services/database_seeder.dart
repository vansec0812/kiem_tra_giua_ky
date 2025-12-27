import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class DatabaseSeeder {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Future<void> seedData() async {
    // 1. Tạo 15 sản phẩm mẫu
    List<Map<String, dynamic>> sampleProducts = List.generate(15, (index) => {
      'name': 'Sản phẩm ${index + 1}',
      'description': 'Mô tả chi tiết cho sản phẩm ${index + 1}',
      'price': 100000.0 + (index * 50000),
      'category': index < 5 ? 'Electronics' : (index < 10 ? 'Clothing' : 'Food'),
      'brand': 'Brand ${index % 3}',
      'stock': 10 + index,
      'imageUrl': 'https://picsum.photos/200?random=$index',
      'rating': 4.5,
      'reviewCount': 10,
      'isAvailable': true,
      'createdAt': FieldValue.serverTimestamp(),
    });

    for (var p in sampleProducts) {
      await _db.collection('products').add(p);
    }

    // 2. Tạo 5 khách hàng mẫu
    for (int i = 1; i <= 5; i++) {
      await _db.collection('customers').add({
        'fullName': 'Khách hàng $i',
        'email': 'customer$i@example.com',
        'phoneNumber': '090123456$i',
        'address': '$i Đường ABC',
        'city': 'Hồ Chí Minh',
        'postalCode': '70000',
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });
    }

    print("--- ĐÃ ĐỔ DỮ LIỆU MẪU THÀNH CÔNG ---");
  }
}