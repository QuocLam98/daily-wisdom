# Daily Wisdom – Hướng dẫn phát triển

> Trạng thái: **khung dự án (scaffold)** dựng từ bộ Discovery 01–14. Discovery baseline chưa được PO phê duyệt
> (14_Discovery_Approval_Checklist.md): mọi quyết định kỹ thuật ở đây là đề xuất, chờ Technical Design/PoC.

## Kiến trúc chạy ngầm

App chủ yếu "sống" ngoài giao diện: widget và thông báo hoạt động khi app không mở và không có mạng.

```
Flutter (app / isolate nền)                    Native (không cần Flutter chạy)
───────────────────────────                    ────────────────────────────────
ContentRepository  ─► DailyScheduler ─┬─► WidgetBridge ── dw_schedule (366 ngày) ──► Android AppWidget
 (current/backup/bundled)             │                    SharedPreferences /        └ AlarmManager khi qua ngày
                                      │                    iOS App Group              └ receiver khởi động lại/đổi giờ
                                      │                                             ► iOS WidgetKit timeline
                                      └─► NotificationService ── 30 thông báo cục bộ đặt lịch sẵn (OS gửi)
WorkManager (Android, 12h) ─► BackgroundSync.syncAll  (gia hạn lịch, không cần mạng)
```

- **Lịch chung** (`lib/domain/daily_scheduler.dart`): xoay vòng theo `order`, mốc 01/01/2026, UTC+7,
  ngày kỷ niệm được ưu tiên, bỏ qua các câu đã thu hồi, ghim câu "hôm nay" để cập nhật kho giữa ngày không làm đổi daily.
- **Ngày hiệu lực** = giờ UTC+7 trừ giờ chuyển lời dạy (mặc định 00:00). Dart, Kotlin và Swift dùng cùng một công thức.
- **Widget**: Flutter ghi sẵn 366 ngày. Native tự chọn mục theo ngày, nên widget vẫn chạy khi app không được mở cả năm.
  Thời điểm làm mới thực tế do OS quyết định (DEC-HSW-022), không cam kết làm mới đúng giờ.
- **Thông báo**: opt-in, im lặng, mỗi ngày 1 lần, không gửi bù, được lên lịch trước 30 ngày (iOS giới hạn 64).
  Lịch được gia hạn mỗi lần mở app hoặc khi WorkManager chạy (Android).
- **Nội dung**: gói đầy đủ, ký Ed25519, cài đặt nguyên tử, giữ 1 bản dự phòng, nếu lỗi thì quay về gói đóng sẵn.
  Kiểm tra cập nhật tối đa 1 lần/24h khi mở app, hoặc khi bấm thủ công. Gói chỉ được cài sau khi người dùng xác nhận.

| Thư mục | Nội dung |
| --- | --- |
| `lib/core` | Cấu hình, thời gian UTC+7, chuẩn hóa tiếng Việt |
| `lib/data` | Model CD-01–20, kho nội dung, updater, settings/favorites |
| `lib/domain` | Lịch chung |
| `lib/background` | Cầu nối widget, thông báo, tác vụ nền |
| `lib/ui` | 5 tab Hôm nay/Khám phá/Yêu thích/Widget/Cài đặt, chi tiết, onboarding, giới thiệu |
| `android/app/src/main` | Manifest, AppWidget Kotlin, layout |
| `ios/DailyWisdomWidget` | Mã nguồn Widget Extension (SwiftUI) |
| `assets/content` | Gói nội dung đóng sẵn (**hiện là DỮ LIỆU MẪU**) |
| `tools/content` | Kiểm tra, sinh khóa, ký gói |

## Thiết lập lần đầu

1. Cài Flutter SDK (stable) và Android Studio. Muốn build iOS thì cần thêm macOS + Xcode.
2. `powershell -ExecutionPolicy Bypass -File scripts/bootstrap.ps1`: script sinh gradle/Xcode project, chạy `pub get` và `flutter test`.
3. **Android**: `flutter_local_notifications` yêu cầu core library desugaring. Trong `android/app/build.gradle(.kts)` thêm:
   ```kotlin
   android { compileOptions { isCoreLibraryDesugaringEnabled = true } }
   dependencies { coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") }
   ```
   Đổi `applicationId` nếu PO chốt định danh khác.
4. **iOS** (trên Xcode):
   - Thêm target *Widget Extension* tên `DailyWisdomWidget` (bỏ chọn Configuration Intent), rồi thay file Swift được sinh ra
     bằng `ios/DailyWisdomWidget/DailyWisdomWidget.swift`.
   - Bật capability *App Groups* `group.vn.dailywisdom` cho cả Runner lẫn extension. Deployment target nên chọn iOS 16
     (lock screen); min OS sẽ chốt sau khảo sát/PoC (OI-109).
   - `Info.plist` của Runner: thêm URL scheme `dailywisdom` (`CFBundleURLTypes`).
   - `AppDelegate.swift`: thêm `UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate`
     (theo hướng dẫn của flutter_local_notifications).
   - Loại thư mục dữ liệu khỏi iCloud backup (DEC-DS-014): việc này sẽ làm ở PoC Data Storage.

## Chạy & kiểm thử

```bash
flutter test                       # lịch chung, UTC+7, tìm kiếm không dấu
flutter run                        # thiết bị / emulator
node tools/content/validate.mjs assets/content/bundled_pack.json
```

## Quy trình nội dung

1. SME soạn gói theo schema của `assets/content/bundled_pack.json` (CD-01–20, `order`, `sequence` tăng dần).
2. `node tools/content/validate.mjs pack.json --release`: lệnh này chặn dữ liệu mẫu, gói có dưới 2 người duyệt,
   thiếu quyền sử dụng hoặc thiếu tập/trang.
3. Sinh khóa một lần, lưu **ngoài repo**: `node tools/content/keygen.mjs k1 <thư-mục-an-toàn>`. Đưa khóa công khai vào
   `AppConfig.trustedPublicKeys`.
4. Ký gói: `node tools/content/sign-pack.mjs pack.json k1 <private.pem> latest.json`, rồi đưa `latest.json` lên HTTPS endpoint
   (`AppConfig.contentEndpoint`).
5. Thu hồi: thêm id vào `revoked` (tùy chọn `replacements`), tăng `sequence`, ký và phát hành lại.

> Không dùng AI để tạo câu gán cho Bác. Gói đóng sẵn hiện chỉ có 10 mục `SAMPLE-*` để chạy thử.
> Trước Pilot phải thay bằng 90 lời dạy đã được hai người kiểm chứng (DEC-CM-003, DEC-PS-010).

## Việc còn mở (theo Discovery)

| Hạng mục | Tham chiếu |
| --- | --- |
| Min OS, target SDK, device matrix; độ trễ làm mới widget; pin | OI-109–110, OI-027–041, PoC Home/Lock |
| Widget lock screen Android (đa số thiết bị không hỗ trợ), dự phòng bằng Home + Notification | CRISK-04, DEC-LSW-009 |
| Nhắc đọc dự phòng (generic) khi hết lịch thông báo: chưa triển khai, chờ PO duyệt | FR-015, NEW-GAP-02 |
| Endpoint, khóa ký, privacy URL, email hỗ trợ (`TBD` trong `lib/core/config.dart`) | OI-112–114 |
| Small/Large/Inline, lịch tra cứu, chia sẻ: chưa làm (Official/Post MVP) | 07_MVP_Scope.md |
