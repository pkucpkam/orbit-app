# Quỹ Đạo (orbit-app) 🪐

Ứng dụng Flutter quản lý thu chi cá nhân và tích lũy tiết kiệm theo tiến độ quỹ đạo trực quan. Giao diện được thiết kế chuẩn mực theo ngôn ngữ thiết kế **Mastercard** (nền kem ấm `#F3F0EE`, bo góc viên thuốc `StadiumBorder`, vòng quỹ đạo cam `#CF4500`). Backend xây dựng trên **Cloud Firestore** và **Firebase Authentication** với kiến trúc **Offline-First**.

---

## 🌟 Tính Năng Nổi Bật

### 1. Thu chi & ví
- Ghi nhanh từ nút `+` ở mọi tab: Chi, Thu, Chuyển ví, Gửi và Rút tiết kiệm. Bàn phím số có phím 000, nhớ ví và danh mục dùng gần nhất.
- Vuốt trái để xóa (Hoàn tác trong 5 giây), vuốt phải để sửa. Tìm không dấu, lọc kết hợp theo ví, danh mục và loại.
- Khoản chi cố định hằng tháng: liệt kê một lần, chi xong tick để trừ ví, bỏ tick để hoàn lại.
- Giao dịch định kỳ (lương, tiền nhà, gói thuê bao) tự ghi khi đến hạn và mở app.
- Số dư ví, tổng tháng và mục tiêu cập nhật trong một `WriteBatch`, ghi được cả khi offline.

### 2. Ngân sách
- Dự tính thu và chi theo danh mục từng tháng, sao chép từ tháng trước, so sánh với thực tế.
- "Còn có thể chi" và mức chi mỗi ngày, tính theo ngày bắt đầu tháng tùy chọn (1–28).
- Báo khi một danh mục chạm 80% và 100%, mỗi mức một lần mỗi tháng.

### 3. Tiết kiệm & động lực
- Mục tiêu có hạn, số cần gom mỗi tháng, trạng thái Đúng tiến độ / Chậm / Quá hạn, bốn cột mốc 25–50–75–100%.
- Chuỗi ngày ghi chép, nút "Hôm nay không chi", tổng kết khi xem lại tháng đã qua.
- Nhắc ghi chép hằng ngày (mặc định 21:00, đổi giờ hoặc tắt trong Cài đặt).

### 4. Báo cáo
- Theo tháng, quý, năm: cơ cấu chi, đường thu chi 6 hoặc 12 tháng, dự tính và thực tế, 5 khoản chi lớn nhất.

### 5. Dữ liệu & bảo mật
- Khóa bằng vân tay, khuôn mặt hoặc mã khóa màn hình.
- Xuất CSV theo khoảng ngày, liên kết tài khoản khách, xóa tài khoản kèm toàn bộ dữ liệu.

---

## 🛠️ Công Nghệ Sử Dụng

- **Framework:** Flutter 3.x (Dart 3.x) — Hỗ trợ Android & iOS
- **State Management:** Flutter Riverpod (`flutter_riverpod`)
- **Điều hướng:** GoRouter (`go_router`) với `StatefulShellRoute` 4 tab độc lập
- **Backend & Cloud:** Firebase Core, Firebase Auth (Google, Email/Password, Khách), Cloud Firestore (Offline Persistence)
- **Bảo mật:** Firebase App Check (`PlayIntegrityProvider` trên Android, `AppAttestProvider` trên iOS)
- **Thông báo Cục bộ:** `flutter_local_notifications` & `timezone`
- **Biểu đồ:** `fl_chart`
- **Model sinh mã:** `freezed`, `json_serializable`, `build_runner`
- **Kiểm thử:** `flutter_test`, `fake_cloud_firestore`, `mocktail`

---

## 📂 Cấu Trúc Thư Mục Feature-First

```text
lib/
├── bootstrap.dart                  # Khởi tạo Firebase, App Check, tùy chọn thiết bị
├── app.dart                        # MaterialApp theme & router
├── core/                           # Tiện ích dùng chung toàn ứng dụng
│   ├── router/                     # GoRouter: 4 tab + điều hướng theo phiên đăng nhập
│   ├── services/                   # Thông báo, sinh trắc học, chia sẻ file, tùy chọn
│   ├── strings/                    # Toàn bộ hằng số chuỗi UI tiếng Việt (AppStrings)
│   ├── theme/                      # AppTokens (màu sắc, typography, border radius)
│   ├── utils/                      # money_format, month_key (hàm thuần)
│   └── widgets/                    # Core widgets (PillButton, BudgetBar, OrbitRing...)
├── data/                           # Lớp dữ liệu trung tâm & Firestore Repositories
│   ├── firestore_paths.dart        # Quy ước đường dẫn Firestore
│   ├── models/                     # Data models (Freezed)
│   ├── providers/                  # Real-time state providers
│   └── repositories/               # Auth, User, Wallet, Category, Tx, Budget, Goal
└── features/                       # Các tính năng theo mô hình Feature-First
    ├── auth/                       # Chào mừng, đăng nhập, thiết lập, khóa app
    ├── home/                       # Khung 4 tab, Tổng quan, streak
    ├── transactions/               # Tab Giao dịch & TransactionSheet
    ├── budgets/                    # Tab Ngân sách & BudgetSheet
    ├── savings/                    # Tab Tiết kiệm, chi tiết mục tiêu, cột mốc
    ├── reports/                    # Báo cáo
    ├── recurring/                  # Giao dịch định kỳ
    ├── guide/                      # Hướng dẫn sử dụng
    └── settings/                   # Cài đặt, ví, danh mục, xuất dữ liệu
```

---

## 🚀 Hướng Dẫn Cài Đặt & Chạy Ứng Dụng

### 1. Cài đặt Dependencies
```bash
flutter pub get
```

### 2. Sinh mã Model (nếu có cập nhật Freezed)
```bash
dart run build_runner build --delete-conflicting-outputs
```

### 3. Chạy Ứng dụng
- **Môi trường Phát triển (Dev):**
  ```bash
  flutter run -t lib/main_dev.dart
  ```
- **Môi trường Sản phẩm (Prod):**
  ```bash
  flutter run -t lib/main_prod.dart
  ```
- **Đăng nhập Google trên Android** cần truyền OAuth Web Client ID:
  ```bash
  flutter run -t lib/main_dev.dart --dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>
  ```

---

## 🧪 Kiểm Thử & Kiểm Tra Chất Lượng Mã Nguồn

Dự án áp dụng quy chuẩn phân tích tĩnh nghiêm ngặt và kiểm thử toàn diện:

- **Định dạng mã nguồn:**
  ```bash
  dart format .
  ```
- **Phân tích tĩnh (bắt buộc 0 lỗi):**
  ```bash
  flutter analyze
  ```
- **CI:** GitHub Actions (`.github/workflows/ci.yml`) chạy format, analyze, test và test rules cho mỗi pull request và khi push lên `main`.
- **Chạy toàn bộ Unit & Widget Tests:**
  ```bash
  flutter test
  ```

---

## 🔒 Quy Chuẩn Bảo Mật & Tệp Nhạy Cảm

Các tệp cấu hình và khóa bí mật sau đã được cấu hình trong `.gitignore` để tránh rò rỉ:
- `google-services.json` (Android credentials)
- `GoogleService-Info.plist` (iOS credentials)
- `lib/firebase_options.dart`
- `*.keystore`, `*.jks`, `*.p8`, `*.p12`, `key.properties`, `local.properties`
- `.env*` và `service-account*.json`
- `.agents/` và `skills-lock.json`

---

## 📖 Tài Liệu Dự Án

- [docs/spec.md](file:///f:/Project/orbit-app/docs/spec.md): Nguồn sự thật (Source of Truth) về 18 chức năng và công thức tài chính.
- [docs/progress.md](file:///f:/Project/orbit-app/docs/progress.md): Bảng theo dõi tiến độ chi tiết 5 giai đoạn roadmap.
- [docs/architecture.md](file:///f:/Project/orbit-app/docs/architecture.md): Quy ước kiến trúc và đặt tên layers.
- [DESIGN.md](file:///f:/Project/orbit-app/DESIGN.md): Đặc tả màu sắc, typography và phong cách thiết kế Mastercard.
- [agent/rules.md](file:///f:/Project/orbit-app/agent/rules.md): 11 quy tắc bất di bất dịch của dự án.
