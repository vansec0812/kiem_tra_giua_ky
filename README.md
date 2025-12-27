# BÁO CÁO BÀI THI KẾT THÚC HỌC PHẦN - LẬP TRÌNH DI ĐỘNG

## 📝 Thông tin sinh viên
* **Họ và Tên:** Nguyễn Văn Séc
* **Mã số sinh viên:** **2351060485**
* **Lớp:** 65CNTT

---

## 🌟 Tổng quan dự án
Ứng dụng quản lý bán hàng tích hợp **Firebase Real-time** hỗ trợ quy trình khép kín: Đăng ký, Đăng nhập, Duyệt sản phẩm, Giỏ hàng và Đặt hàng.

## ✨ Các tính năng đã hoàn thiện
1. **Quản lý Tài khoản:** Đăng ký/Đăng nhập với hệ thống **Validate input** chuẩn (Kiểm tra Email, SĐT).
2. **Sản phẩm Real-time:** Hiển thị danh sách, tìm kiếm và lọc theo danh mục/giá bằng **StreamBuilder**.
3. **Logic Tồn kho:** - Tự động trừ kho khi nhấn "THÊM" vào giỏ hàng.
    - Hoàn trả tồn kho khi giảm số lượng hoặc xóa món hàng khỏi giỏ.
4. **Đặt hàng:** Form thanh toán bằng **BottomSheet**, tính phí ship (30.000đ) và lưu đơn hàng lên Cloud Firestore.
5. **Lịch sử đơn hàng:** Xem các đơn đã đặt và hỗ trợ chức năng **Hủy đơn** kèm logic hoàn kho tự động.

## 🛠 Hướng dẫn vận hành
1. Chạy lệnh `flutter pub get`.
2. Mở `main.dart`, bật dòng `await DatabaseSeeder.seedData();` để khởi tạo dữ liệu mẫu, sau đó tắt đi.
3. Nhấn `F5` để chạy ứng dụng.

---
*Ghi chú: AppBar mọi màn hình đều hiển thị MSSV 2351060485 theo yêu cầu.*