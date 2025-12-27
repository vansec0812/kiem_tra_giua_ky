import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
// Đã sửa đường dẫn import chính xác theo thư mục services của bạn
import 'firebase_options.dart';
import 'screens/login_screen.dart';
// Import seeder để giải quyết vấn đề database trống
import 'services/database_seeder.dart';

void main() async {
  // Đảm bảo Flutter đã sẵn sàng
  WidgetsFlutterBinding.ensureInitialized();

  // Khởi tạo Firebase với cấu hình tự động
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // QUAN TRỌNG: Bạn hãy bỏ dấu // ở dòng dưới đây, chạy App một lần duy nhất
  // để đổ 15 sản phẩm và 5 khách hàng lên Firestore, sau đó đóng app và thêm // lại.
  // await DatabaseSeeder.seedData();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // Yêu cầu bắt buộc: Tiêu đề ứng dụng chứa MSSV
      title: 'Todolist App - 2351060485',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // Màn hình khởi đầu là Đăng nhập theo yêu cầu 4.1
      home: const LoginScreen(),
    );
  }
}