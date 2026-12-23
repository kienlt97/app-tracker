# Sổ Chi Tiêu

Ứng dụng iOS 27 đọc thông báo biến động số dư **Techcombank** và **VPBank NEO** qua Shortcuts Notification trigger, lưu giao dịch bằng SwiftData và thống kê chi tiêu theo tháng.

## Yêu cầu

- iPhone chạy **iOS 27** trở lên (đã thiết kế cho iOS 27.2.1).
- **Apple Developer Program** để ký và phân phối qua TestFlight.
- **Codemagic** hoặc một máy Mac có **Xcode 27** để build. Không build trực tiếp trên Windows được.
- Tài khoản ngân hàng bật thông báo đẩy có nội dung số tiền và số dư.

## Tính năng

- Hai App Intent cho Shortcuts:
  - `Nhập giao dịch Techcombank`
  - `Nhập giao dịch VPBank NEO`
- Parser riêng cho từng ngân hàng, dựa trên mẫu thông báo thực tế.
- Lưu số tiền, số dư sau giao dịch, tài khoản đã che, nội dung, thời gian, ngân hàng, danh mục.
- Chống trùng theo ngân hàng, số tiền, số dư, tài khoản, thời gian và nội dung.
- Thống kê chi tiêu tháng: tổng chi, số giao dịch, trung bình/ngày, so sánh tháng trước, biểu đồ theo ngày, tổng theo danh mục.
- Nhập, sửa, xoá giao dịch thủ công.
- Nhật ký 100 thông báo gần nhất để kiểm tra việc gán biến Shortcuts; có thể xoá bất cứ lúc nào.
- Dữ liệu chỉ lưu trên thiết bị, không có server.

## Cấu trúc project

```text
codemagic.yaml
project.yml
Scripts/generate_app_icon.ps1
ExpenseTracker/
  App/
  Intents/
  Models/
  Resources/Assets.xcassets
  Services/
  Utilities/
  Views/
  Info.plist
ExpenseTrackerTests/
README.md
```

Project dùng **XcodeGen**: `project.yml` là nguồn chính để sinh `ExpenseTracker.xcodeproj`; file `.xcodeproj` không được commit.

## Trước khi build

1. Đổi Bundle ID `com.luutrungkien.expensetracker` thành Bundle ID duy nhất của bạn:
   - `project.yml`: `PRODUCT_BUNDLE_IDENTIFIER` của target `ExpenseTracker`.
   - `codemagic.yaml`: `environment.ios_signing.bundle_identifier`.
   - Có thể đổi luôn Bundle ID của target test trong `project.yml`.
2. Tạo app trên App Store Connect với đúng Bundle ID đó.
3. Push source lên GitHub, GitLab hoặc Bitbucket.
4. Trên Codemagic:
   - Thêm application và chọn repository.
   - Chọn cấu hình `codemagic.yaml`.
   - Tạo integration App Store Connect tên `AppStoreConnect` (hoặc đổi tên trong `codemagic.yaml`).
   - Cấu hình iOS code signing/Developer Portal integration để Codemagic lấy certificate và provisioning profile.
5. Chạy workflow `ios-testflight`. Sau khi build xong, bản build được đưa lên TestFlight; cài bằng TestFlight trên iPhone.

`codemagic.yaml` dùng `xcode: latest`. Nếu image của Codemagic chưa có Xcode 27, chọn phiên bản Xcode 27.x trong cấu hình build. Xcode 27.3 yêu cầu macOS Tahoe 26.6 trở lên.

Build và chạy test trên Mac:

```bash
brew install xcodegen
xcodegen generate
open ExpenseTracker.xcodeproj
```

Trong Xcode, chọn Development Team cho target `ExpenseTracker`, chọn iPhone thật rồi Run. Bộ test parser nằm trong scheme `ExpenseTracker`.

## Cấu hình Shortcuts trên iPhone

Mở app Sổ Chi Tiêu một lần sau khi cài để App Intents được đăng ký với Shortcuts.

### Techcombank

1. Mở **Shortcuts**, tạo shortcut mới.
2. Thêm trigger **Notification** trong mục **Automation** của editor.
3. Chọn app **Techcombank**.
4. Bỏ trống bộ lọc lúc đầu để tránh lọc sai trường. Tắt xác nhận trước khi chạy và bật trigger.
5. Thêm action **Nhập giao dịch Techcombank** của app Sổ Chi Tiêu.
6. Gắn các biến của trigger vào tham số:

   | Biến từ trigger | Tham số App Intent |
   |---|---|
   | Title | Title |
   | Subtitle | Subtitle |
   | Body | Body |
   | Date | Thời gian thông báo |

7. Lưu shortcut và kiểm tra automation đang bật.

### VPBank NEO

Làm tương tự với app **VPBank NEO** và action **Nhập giao dịch VPBank NEO**.

Mapping mẫu:

```text
Trigger Title    -> "- 2,000 đ"
Trigger Subtitle -> "Tài khoản: 03*****21"
Trigger Body     -> "Số dư: 1,011,846 đ..."
Trigger Date     -> Thời gian thông báo
```

## Kiểm tra và xử lý sự cố

- Mở app → **Cài đặt** → **Nhật ký nhận thông báo** để xem thông báo nào đã được chuyển vào app.
- Nếu log báo **Bỏ qua**: mở log để kiểm tra Title, Subtitle, Body có bị trống hoặc gắn nhầm biến không.
- Nếu action của app không xuất hiện trong Shortcuts: mở app Sổ Chi Tiêu một lần, đợi vài giây, tìm lại theo tên app hoặc tên action; khởi động lại Shortcuts nếu cần.
- Nếu nhận được thông báo ngân hàng nhưng app không có log: kiểm tra trigger Notification đã bật chưa, app ngân hàng có cho hiển thị nội dung trên màn hình khoá/Notification Center không, và automation có đang bị tắt không.
- Bật hiển thị nội dung thông báo: **Settings → Notifications → Techcombank/VPBank NEO → Show Previews → Always** (hoặc When Unlocked). Nếu preview bị ẩn, trigger có thể chỉ nhận được nội dung chung chung.
- Nếu có quá nhiều thông báo không phải giao dịch, có thể thêm bộ lọc trigger (ví dụ Title bắt đầu bằng dấu `-`) sau khi đã xác nhận mapping qua nhật ký. Parser vẫn tự bỏ qua OTP, quảng cáo và thông báo không có số tiền, tài khoản hoặc số dư.
- VPBank NEO: dùng thông báo biến động số dư trên app. SMS VPBank có thể bỏ qua giao dịch nhỏ tùy gói và không được dùng trong project này.

## Dữ liệu mẫu đã được parser hỗ trợ

Techcombank:

```text
Title:    - VND 2,000
Subtitle: Tài khoản: 19075103880018
Body:     Số dư: VND 125,000
          LUU TRUNG KIEN chuyen
```

Kết quả: chi tiêu `2,000 ₫`, số dư `125,000 ₫`, tài khoản `••••0018`, nội dung `LUU TRUNG KIEN chuyen`.

VPBank NEO:

```text
Title:    - 2,000 đ
Subtitle: Tài khoản: 03*****21
Body:     Số dư: 1,011,846 đ...
```

Kết quả: chi tiêu `2,000 ₫`, số dư `1,011,846 ₫`, tài khoản `03*****21`.

Nếu banner VPBank có thêm nội dung giao dịch, parser sẽ lưu phần đó làm ghi chú. Mẫu banner hiện tại không có nội dung và mã giao dịch; thời gian giao dịch lấy từ biến Date của trigger, nếu không có thì lấy thời điểm app nhận thông báo.

## Giới hạn

- App không đọc trực tiếp Notification Center. Shortcuts nhận notification rồi chuyển dữ liệu vào App Intent của app.
- Người dùng phải tự tạo automation một lần; app không thể tự tạo automation thay người dùng.
- Chỉ hoạt động với iOS 27 trở lên.
- Trigger Notification có thể bỏ sót khi nhiều thông báo đến dồn dập. Nhật ký giúp phát hiện các lần bị bỏ qua.
- Thống kê chi tiêu tháng chỉ tính giao dịch ghi nợ (`-`). Giao dịch ghi có (`+`) vẫn được lưu vào lịch sử nhưng không cộng vào tổng chi tiêu.
- Banner thông báo không có mã giao dịch, ngân hàng nhận hoặc ngày chuyển chính xác như màn hình thành công.
- Repo được tạo trên Windows; source chưa được build thử cục bộ. Lần build đầu trên Codemagic/Xcode 27 cần kiểm tra Bundle ID, code signing và phiên bản Xcode.
