import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'product_list_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  void _login() async {
    if (_formKey.currentState!.validate()) {
      // Lưu email vào bộ nhớ máy
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_email', _emailController.text);

      if (!mounted) return;
      // Hiển thị hiệu ứng chuyển cảnh mượt mà
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ProductListScreen())
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 1. AppBar chuẩn yêu cầu đề thi
      appBar: AppBar(
        title: const Text("Đăng nhập - 2351060485"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          // Hiệu ứng gradient nhẹ cho nền
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: [Colors.blueAccent.withOpacity(0.1), Colors.white],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 40),
                // 2. Icon đại diện ứng dụng
                const Icon(Icons.shopping_bag_outlined, size: 100, color: Colors.blueAccent),
                const SizedBox(height: 10),
                const Text(
                  "CHÀO MỪNG ĐẾN VỚI CỬA HÀNG CỦA SÉC",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                ),
                const Text("Vui lòng đăng nhập để tiếp tục mua sắm"),
                const SizedBox(height: 50),

                // 3. Ô nhập Email được bo tròn (Modern TextField)
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: "Email đăng nhập",
                    hintText: "example@gmail.com",
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  validator: (v) => (v == null || !v.contains("@")) ? "Email không hợp lệ" : null,
                ),
                const SizedBox(height: 30),

                // 4. Nút bấm Đăng nhập sang trọng
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 5,
                    ),
                    child: const Text("VÀO CỬA HÀNG", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),

                const SizedBox(height: 20),

                // 5. Nút chuyển sang trang đăng ký
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Chưa có tài khoản?"),
                    TextButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                      child: const Text("Đăng ký ngay", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}