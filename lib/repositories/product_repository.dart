import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductRepository {
  final CollectionReference _productCol = FirebaseFirestore.instance.collection('products');

  Stream<List<Product>> getProductsStream() {
    return _productCol.snapshots().map((snap) =>
        snap.docs.map((doc) => Product.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList());
  }

  Future<void> updateStock(String productId, int changeAmount) async {
    await _productCol.doc(productId).update({
      'stock': FieldValue.increment(changeAmount)
    });
  }
}