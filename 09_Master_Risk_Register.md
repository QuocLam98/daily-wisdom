# Master Risk Register – consolidated draft

| Risk | Impact | Mitigation | Owner đề xuất |
| --- | --- | --- | --- |
| CRISK-01 | Sai nguồn/quyền nội dung | High | Hai người duyệt, evidence, thu hồi | SME/PO |
| CRISK-02 | Không đủ 90 câu | High | Theo dõi readiness, chuẩn bị song song | SME |
| CRISK-03 | OS trì hoãn widget/notification | High | PoC, fallback, không SLA tuyệt đối | Technical Lead |
| CRISK-04 | Android Lock không hỗ trợ | High | Khảo sát, Home fallback | Technical Lead |
| CRISK-05 | Trích ngắn sai nghĩa | High | Duyệt excerpt từng layout | SME |
| CRISK-06 | Thiết bị offline không nhận thu hồi | High | Danh sách thu hồi khi cập nhật, giải thích giới hạn | PO/Tech |
| CRISK-07 | Gói giả mạo hoặc update mất dữ liệu | High | Xác thực, atomic recovery, test | Security/Tech |
| CRISK-08 | Dữ liệu nội bộ hoặc quyền quá mức | High | Public only, audit, least privilege | Security |
| CRISK-09 | Thiếu tester Android | High | Kiểm tra điều kiện account; tester bổ sung nếu PO duyệt | PO |
| CRISK-10 | Chưa có account hoặc mất khóa | High | Đăng ký sớm, MFA, recovery | PO |
| CRISK-11 | Store từ chối hoặc chậm | High | Compliance gate, buffer | PO/Tech |
| CRISK-12 | Vượt ngân sách hoặc thiếu thiết bị | High | PoC, approval chi phí | PO |
| CRISK-13 | Thiếu chủ thể bàn giao | High | Thỏa thuận trước Official | PO |
| CRISK-14 | AI sinh code lỗi hoặc dependency rủi ro | High | Review, scan, manual test | Tech/Security |
| CRISK-15 | KPI không đo được không tracking | Medium | Khảo sát tự nguyện, test evidence | QA/PO |
| CRISK-16 | Scope creep | High | Baseline và CR | PO |

ID hợp nhất mới, không xóa risk gốc. Chưa đủ nguyên văn R-001–111 để lập mapping từng dòng; cần đối chiếu.
