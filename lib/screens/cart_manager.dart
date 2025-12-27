import '../models/order_model.dart';
import '../models/product_model.dart';

class CartManager {
  static List<OrderItem> items = [];

  static double get total => items.fold(0, (sum, item) => sum + item.subtotal);

  static void addToCart(Product p) {
    int index = items.indexWhere((item) => item.productId == p.productId);
    if (index != -1) {
      incrementQuantity(index);
    } else {
      items.add(OrderItem(
        productId: p.productId, productName: p.name,
        quantity: 1, price: p.price, subtotal: p.price,
      ));
    }
  }

  // Tăng số lượng (Phần 4.3)
  static void incrementQuantity(int index) {
    int newQty = items[index].quantity + 1;
    items[index] = OrderItem(
      productId: items[index].productId,
      productName: items[index].productName,
      quantity: newQty,
      price: items[index].price,
      subtotal: newQty * items[index].price,
    );
  }

  // Giảm số lượng (Phần 4.3)
  static void decrementQuantity(int index) {
    if (items[index].quantity > 1) {
      int newQty = items[index].quantity - 1;
      items[index] = OrderItem(
        productId: items[index].productId,
        productName: items[index].productName,
        quantity: newQty,
        price: items[index].price,
        subtotal: newQty * items[index].price,
      );
    } else {
      items.removeAt(index); // Nếu giảm xuống 0 thì xóa luôn
    }
  }

  // Xóa món hàng (Phần 4.3)
  static void removeFromCart(int index) {
    items.removeAt(index);
  }
}