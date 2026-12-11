# Master Business Rules – consolidated draft

| Rule | Control | Trace |
| --- | --- | --- |
| CBR-001 | Một quote theo lịch; nguồn truy vết; khám phá không đổi daily | CM-02, MAF-01, UJ-05 |
| CBR-002 | Hiển thị offline, tap đúng ID, refresh theo OS | HSW-01–20 |
| CBR-003 | Layout thích ứng; không cắt sai nghĩa | HSW-01 |
| CBR-004 | Thiết bị hỗ trợ; auth OS; fallback Home/Notification | LSW-01–20 |
| CBR-005 | Trích ngắn đã duyệt | LSW-03 |
| CBR-006 | Mặc định 00:00; lặp hợp lệ; ngày đặc biệt ưu tiên | HSW-04–07,21–22 |
| CBR-007 | Tối đa 3 bước; không báo thành công giả | UJ-02,04; MAF-10 |
| CBR-008 | Không đổi daily | MAF-04 |
| CBR-009 | Lọc local, 10 chủ đề | MAF-05 |
| CBR-010 | Local; giữ ID hợp lệ khi update | PER-10–12 |
| CBR-011 | Không tracking | MAF-07 |
| CBR-012 | Tách nguyên văn | CM-12 |
| CBR-013 | Text trước ảnh sau; quyền tài sản | MAF-08 |
| CBR-014 | Opt-in; 06:00; một lịch/ngày; silent; không gửi bù | NTF-01–22 |
| CBR-015 | PoC không trùng; không sai quote | NTF-14 |
| CBR-016 | System mặc định | PER-01 |
| CBR-017 | Contrast, screen reader; widget theo OS | MAF-13, PER-05 |
| CBR-018 | Không cá nhân hóa từng widget MVP | PER-03–08 |
| CBR-019 | Reset giữ content/favorites | DS-19 |
| CBR-020 | Hiển thị version, hỗ trợ và chính sách | MAF-12 |
| CBR-021 | 90 Pilot; không hết hạn nghiệp vụ | DS-01–03 |
| CBR-022 | Mở app tối đa 1/24h, thủ công; xác nhận | DS-04–07 |
| CBR-023 | Bản hiện tại + một dự phòng; fallback gói sẵn | DS-08,13–18 |
| CBR-024 | App/content/schema độc lập; số lượng/dung lượng | DS-10,20 |
| CBR-025 | Ưu tiên thu hồi; giữ daily nếu hợp lệ | DS-11,21 |
| CBR-026 | Evidence trước xuất bản | PS-01,10; CM-08 |
| CBR-027 | Chống tamper, thay khóa, quyền tối thiểu | PS-05,09,11 |
| CBR-028 | Không tracking; chẩn đoán local chia sẻ thủ công | PS-03–08,13 |
| CBR-029 | 0 Critical/High; chấp nhận rủi ro còn lại | PS-14–18 |
| CBR-030 | App/web; log tối đa 30 ngày tùy điều kiện | PS-19–23 |
| CBR-031 | 30 ngày test đề xuất; pin TBD PoC | HSW-06, DS-02 |
| CBR-032 | Không ads/donation; chi phí mới PO duyệt | MON-01–26 |
| CBR-033 | Android/iOS; 10–20 người 30 ngày; Việt Nam | REL-01–11 |
| CBR-034 | Test/security/UAT; quyền nội dung; manual release | REL-18–36 |
| CBR-035 | Không triển khai | UJ-03, MON-01–03 |
| CBR-036 | Không triển khai MVP | MAF-15, PS-06 |
| CBR-037 | CR và PoC trước mở rộng | NTF-02, LSW-10, PER-03 |

Các rule bổ sung: không AI tạo câu gán Bác; không sửa nghĩa; nguyên văn và giải thích tách biệt; chỉ ảnh có quyền; không nội dung nội bộ; không tự add/remove widget; không bypass auth/DND; không tự bật màn hình; không gửi bù; không ép update; không tự phát hành; không thu hồi tức thời thiết bị offline. Lịch ngày đặc biệt: capability Must, ưu tiên override BR-CM-008/HSW-012 Should cần PO xác nhận cách áp dụng.

Content schema: CD-01 ID, 02 nguyên văn, 03 trích widget, 04 tác giả, 05 chủ đề, 06 tags, 07 nguồn, 08 tập/trang/ấn bản hoặc định danh, 09 ngày nếu biết, 10 bối cảnh, 11 giải thích, 12 link nếu có, 13 sự kiện, 14 trạng thái review, 15 reviewer, 16 ngày review, 17 version, 18 quyền sử dụng, 19 lock excerpt, 20 inline excerpt (hai trường cuối có điều kiện). Chủ đề: đạo đức/lối sống; kỷ luật/trách nhiệm; học tập/rèn luyện; đoàn kết/đồng đội; lao động/công tác; phụng sự Tổ quốc/nhân dân; cần kiệm liêm chính; ý chí/nghị lực; xây dựng quân đội; văn hóa/ứng xử.

Chưa khôi phục toàn bộ BR ID gốc; bảng này là consolidated view để review, không phải baseline thay thế.
