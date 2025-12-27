import 'package:flutter/material.dart';
import '../models/customer_model.dart';
import '../repositories/customer_repository.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _zipController = TextEditingController();

  // Hàm Validate bằng Regex để nâng cao tính chính xác
  String? _validateEmail(String? value) {
    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (value == null || value.isEmpty) return "Vui lòng nhập Email";
    if (!emailRegExp.hasMatch(value)) return "Định dạng Email không hợp lệ";
    return null;
  }

  String? _validatePhone(String? value) {
    final phoneRegExp = RegExp(r'^[0-9]{10,11}$');
    if (value == null || value.isEmpty) return "Vui lòng nhập SĐT";
    if (!phoneRegExp.hasMatch(value)) return "SĐT phải gồm 10-11 chữ số";
    return null;
  }

  void _handleRegister() async {
    // Kích hoạt toàn bộ Validate input
    if (_formKey.currentState!.validate()) {
      try {
        final newCustomer = Customer(
          customerId: DateTime.now().millisecondsSinceEpoch.toString(),
          email: _emailController.text.trim(),
          fullName: _nameController.text.trim(),
          phoneNumber: _phoneController.text.trim(),
          address: _addressController.text.trim(),
          city: _cityController.text.trim(),
          postalCode: _zipController.text.trim(),
          createdAt: DateTime.now(),
          isActive: true,
        );

        await CustomerRepository().addCustomer(newCustomer);

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Đăng ký thành công!"), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Lỗi: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Yêu cầu bắt buộc: Hiển thị MSSV
        title: const Text("Đăng ký - 2351060485"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Icon(Icons.person_add_outlined, size: 80, color: Colors.blueAccent),
              const SizedBox(height: 20),
              const Text("TẠO TÀI KHOẢN MỚI", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),

              // Trường Email
              _buildTextField(_emailController, "Email", Icons.email, _validateEmail),

              // Trường fullName
              _buildTextField(_nameController, "Họ và tên", Icons.person, (v) => v!.isEmpty ? "Nhập họ tên" : null),

              // Trường phoneNumber
              _buildTextField(_phoneController, "Số điện thoại", Icons.phone, _validatePhone, isNumber: true),

              // Trường address
              _buildTextField(_addressController, "Địa chỉ", Icons.home, (v) => v!.isEmpty ? "Nhập địa chỉ" : null),

              // Trường city
              _buildTextField(_cityController, "Thành phố", Icons.location_city, (v) => v!.isEmpty ? "Nhập thành phố" : null),

              // Trường postalCode
              _buildTextField(_zipController, "Mã bưu điện", Icons.mark_as_unread, (v) => v!.isEmpty ? "Nhập mã bưu điện" : null, isNumber: true),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _handleRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text("XÁC NHẬN ĐĂNG KÝ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget dùng chung để tạo TextField đẹp hơn
  Widget _buildTextField(TextEditingController controller, String label, IconData icon, String? Function(String?)? validator, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blueAccent),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        validator: validator,
      ),
    );
  }
}