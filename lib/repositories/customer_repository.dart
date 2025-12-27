import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer_model.dart';

class CustomerRepository {
  final CollectionReference _customerCol = FirebaseFirestore.instance.collection('customers');

  Future<void> addCustomer(Customer customer) async {
    await _customerCol.doc(customer.customerId).set(customer.toMap());
  }

  Stream<List<Customer>> getAllCustomers() {
    return _customerCol.snapshots().map((snap) =>
        snap.docs.map((doc) => Customer.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList());
  }
}