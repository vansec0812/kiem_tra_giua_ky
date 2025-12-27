import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';

class OrderRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final CollectionReference _orderCol = FirebaseFirestore.instance.collection('orders');
  final CollectionReference _productCol = FirebaseFirestore.instance.collection('products');

  // 1. Đặt Hàng (Create Order)
  // Đã sửa: Không trừ kho ở đây nữa vì bạn đã trừ real-time khi cho vào giỏ
  Future<void> createOrder(OrderModel order) async {
    try {
      // Chỉ thực hiện lưu document đơn hàng vào collection 'orders'
      await _orderCol.add(order.toMap());
    } catch (e) {
      print("Lỗi tạo đơn hàng: $e");
      rethrow;
    }
  }

  // 2. Cập nhật Trạng thái Đơn hàng
  // Nếu trạng thái là 'cancelled' (Hủy), chúng ta phải HOÀN TRẢ stock lại cho kho
  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      if (status == "cancelled") {
        await _db.runTransaction((transaction) async {
          DocumentSnapshot oSnap = await transaction.get(_orderCol.doc(orderId));
          if (!oSnap.exists) throw "Đơn hàng không tồn tại!";

          // Lấy danh sách sản phẩm trong đơn hàng để hoàn kho
          List items = oSnap.get('items');
          for (var item in items) {
            DocumentReference pRef = _productCol.doc(item['productId']);
            // Tăng lại số lượng tồn kho tương ứng
            transaction.update(pRef, {'stock': FieldValue.increment(item['quantity'])});
          }

          transaction.update(_orderCol.doc(orderId), {'status': status});
        });
      } else {
        await _orderCol.doc(orderId).update({'status': status});
      }
    } catch (e) {
      print("Lỗi cập nhật trạng thái: $e");
      rethrow;
    }
  }

  // 3. Lấy đơn hàng của Customer (Sửa lỗi báo đỏ trong ảnh image_ea7423.jpg)
  // Stream này giúp màn hình Lịch sử đơn hàng cập nhật Real-time
  Stream<List<OrderModel>> getOrdersByCustomer(String customerId) {
    return _orderCol
        .where('customerId', isEqualTo: customerId)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snap) => snap.docs
        .map((doc) => OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList());
  }

  // 4. Lấy đơn hàng theo Trạng thái
  Future<List<OrderModel>> getOrdersByStatus(String status) async {
    QuerySnapshot snap = await _orderCol.where('status', isEqualTo: status).get();
    return snap.docs
        .map((doc) => OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  }

  // 5. Lấy đơn hàng theo ID
  Future<OrderModel?> getOrderById(String orderId) async {
    DocumentSnapshot doc = await _orderCol.doc(orderId).get();
    if (doc.exists) {
      return OrderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }
}