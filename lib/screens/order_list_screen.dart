import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';

class OrderRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final CollectionReference _orderCol = FirebaseFirestore.instance.collection('orders');

  // Hàm lấy danh sách đơn hàng theo Customer ID (Sửa lỗi ảnh 5)
  Stream<List<OrderModel>> getOrdersByCustomer(String customerId) {
    return _orderCol
        .where('customerId', isEqualTo: customerId)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  // Chức năng hủy đơn hàng (Phần 4.4.3 - 1 điểm)
  Future<void> cancelOrder(String orderId) async {
    await _orderCol.doc(orderId).update({'status': 'cancelled'});
  }
}