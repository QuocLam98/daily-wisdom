# Master Requirement Catalogue – consolidated draft

ID mới là mapping đề xuất, không thay thế ID gốc. Priority theo quyết định có thể truy vết; các mục gộp cần tách tại SRS.

| Canonical ID | Requirement | Priority | Source decision | Acceptance direction |
| --- | --- | --- | --- | --- |
| FR-001 | Daily quote và chi tiết nguyên văn/nguồn | Must | CM-02, MAF-01, UJ-05 | Một quote theo lịch; nguồn truy vết; khám phá không đổi daily |
| FR-002 | Home Widget Medium Android/iOS | Must | HSW-01–20 | Hiển thị offline, tap đúng ID, refresh theo OS |
| FR-003 | Home Widget Small/Large | Should | HSW-01 | Layout thích ứng; không cắt sai nghĩa |
| FR-004 | Lock Widget Rectangular iOS và Android tương thích | Must Conditional | LSW-01–20 | Thiết bị hỗ trợ; auth OS; fallback Home/Notification |
| FR-005 | Lock Inline iOS | Should | LSW-03 | Trích ngắn đã duyệt |
| FR-006 | Lịch chung, UTC+7, giờ đổi tùy chọn | Must | HSW-04–07,21–22 | Mặc định 00:00; lặp hợp lệ; ngày đặc biệt ưu tiên |
| FR-007 | Onboarding, preview, guide, quick add, troubleshooting | Must | UJ-02,04; MAF-10 | Tối đa 3 bước; không báo thành công giả |
| FR-008 | Khám phá danh sách và đọc tiếp | Must | MAF-04 | Không đổi daily |
| FR-009 | Chủ đề và tìm kiếm có/không dấu | Should | MAF-05 | Lọc local, 10 chủ đề |
| FR-010 | Favorites lưu bỏ lưu sắp xếp | Should | PER-10–12 | Local; giữ ID hợp lệ khi update |
| FR-011 | Lịch tra cứu theo ngày | Should | MAF-07 | Không tracking |
| FR-012 | Context/giải thích đã duyệt | Should | CM-12 | Tách nguyên văn |
| FR-013 | Chia sẻ text/ảnh | Could | MAF-08 | Text trước ảnh sau; quyền tài sản |
| FR-014 | Notification local daily | Must | NTF-01–22 | Opt-in; 06:00; một lịch/ngày; silent; không gửi bù |
| FR-015 | Fallback nhắc đọc | Must Conditional | NTF-14 | PoC không trùng; không sai quote |
| FR-016 | Theme System Light Dark | Should | PER-01 | System mặc định |
| FR-017 | Font hệ thống và accessibility | Must | MAF-13, PER-05 | Contrast, screen reader; widget theo OS |
| FR-018 | Một mẫu widget, cấu hình chung | Must | PER-03–08 | Không cá nhân hóa từng widget MVP |
| FR-019 | Reset settings và xóa favorites riêng | Should | DS-19 | Reset giữ content/favorites |
| FR-020 | Thông tin app, hướng dẫn, privacy, nguồn | Must | MAF-12 | Hiển thị version, hỗ trợ và chính sách |
| DR-021 | Kho đóng gói toàn bộ nội dung duyệt | Must | DS-01–03 | 90 Pilot; không hết hạn nghiệp vụ |
| DR-022 | Cập nhật gói đầy đủ qua kho online | Must | DS-04–07 | Mở app tối đa 1/24h, thủ công; xác nhận |
| DR-023 | Atomic update, backup, recovery, migration | Must | DS-08,13–18 | Bản hiện tại + một dự phòng; fallback gói sẵn |
| DR-024 | Version và trạng thái kho | Must | DS-10,20 | App/content/schema độc lập; số lượng/dung lượng |
| DR-025 | Thu hồi và thay thế | Must | DS-11,21 | Ưu tiên thu hồi; giữ daily nếu hợp lệ |
| SEC-026 | Nguồn công khai, quyền sử dụng, hai người duyệt | Must | PS-01,10; CM-08 | Evidence trước xuất bản |
| SEC-027 | HTTPS endpoint duyệt và xác thực gói | Must | PS-05,09,11 | Chống tamper, thay khóa, quyền tối thiểu |
| SEC-028 | Privacy local, không analytics | Must | PS-03–08,13 | Không tracking; chẩn đoán local chia sẻ thủ công |
| SEC-029 | Private repo, review, scan và manual test | Must | PS-14–18 | 0 Critical/High; chấp nhận rủi ro còn lại |
| SEC-030 | Privacy policy và incident | Must | PS-19–23 | App/web; log tối đa 30 ngày tùy điều kiện |
| NFR-031 | Offline First và hiệu năng pin | Must | HSW-06, DS-02 | 30 ngày test đề xuất; pin TBD PoC |
| OPS-032 | Miễn phí, chi phí kiểm soát, bàn giao | Must | MON-01–26 | Không ads/donation; chi phí mới PO duyệt |
| REL-033 | Kênh Pilot và Store chính thức | Must | REL-01–11 | Android/iOS; 10–20 người 30 ngày; Việt Nam |
| REL-034 | Compliance, signing, approval, support | Must | REL-18–36 | Test/security/UAT; quyền nội dung; manual release |
| FR-035 | Không account/cloud sync/ads/đóng góp | Won’t | UJ-03, MON-01–03 | Không triển khai |
| FR-036 | Không tracking, ranking, chatbot, CMS riêng, journal | Won’t | MAF-15, PS-06 | Không triển khai MVP |
| FR-037 | Push, rich notification, quiet hours, wallpaper, theme nâng cao | Could – Post MVP | NTF-02, LSW-10, PER-03 | CR và PoC trước mở rộng |

Gap: chưa có nguyên văn đầy đủ các catalogue PER/DS/PS/MON, OFF/PKG/PM/MC và một số danh mục trước. Không coi bảng rút gọn là thay thế các catalogue đã duyệt. Cần đối chiếu trước baseline; SRS sẽ bổ sung actor, flows, preconditions, I/O, exception, constraints và AC chi tiết.
