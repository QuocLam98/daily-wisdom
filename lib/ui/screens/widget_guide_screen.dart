import 'dart:io';

import 'package:flutter/material.dart';

import '../../background/widget_bridge.dart';
import '../app_state.dart';

/// Quản lý widget: preview, quick add (nếu hỗ trợ), hướng dẫn theo OS, xử lý sự cố (FR-007).
/// Không báo "thành công" giả: chỉ OS xác nhận việc thêm widget.
class WidgetGuideScreen extends StatelessWidget {
  const WidgetGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final q = s.todayQuote;
    final c = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Widget')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Xem trước', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          // Preview widget Medium.
          Container(
            height: 150,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: c.primaryContainer, borderRadius: BorderRadius.circular(24)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('LỜI BÁC MỖI NGÀY', style: TextStyle(fontSize: 11, letterSpacing: 1.2, color: c.onPrimaryContainer)),
                const SizedBox(height: 8),
                Expanded(
                  child: Text(q.widgetExcerpt,
                      style: TextStyle(fontSize: 16, color: c.onPrimaryContainer), overflow: TextOverflow.fade),
                ),
                Text('— ${q.author}', style: TextStyle(fontSize: 12, color: c.onPrimaryContainer)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FutureBuilder<bool>(
            future: WidgetBridge.isPinSupported(),
            builder: (context, snap) {
              if (snap.data != true) return const SizedBox.shrink();
              return FilledButton.icon(
                icon: const Icon(Icons.add_to_home_screen),
                label: const Text('Thêm widget vào màn hình chính'),
                onPressed: () async {
                  await WidgetBridge.requestPin();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Đã gửi yêu cầu. Hãy xác nhận trên hộp thoại của hệ thống.'),
                    ));
                  }
                },
              );
            },
          ),
          const SizedBox(height: 16),
          _Guide(title: 'Màn hình chính', steps: Platform.isIOS ? _iosHome : _androidHome),
          _Guide(title: 'Màn hình khóa', steps: Platform.isIOS ? _iosLock : _androidLock),
          const _Guide(title: 'Widget không đổi lời dạy?', steps: _troubleshoot),
        ],
      ),
    );
  }

  static const _androidHome = [
    'Nhấn giữ vào vùng trống trên màn hình chính.',
    'Chọn "Widget", tìm "Lời Bác Mỗi Ngày".',
    'Kéo widget ra màn hình; có thể nhấn giữ để đổi kích thước.',
  ];
  static const _iosHome = [
    'Nhấn giữ vào vùng trống cho tới khi biểu tượng rung.',
    'Chạm dấu "+" ở góc trên, tìm "Lời Bác Mỗi Ngày".',
    'Chọn kích thước (khuyến nghị Vừa) rồi "Thêm tiện ích".',
  ];
  static const _iosLock = [
    'Yêu cầu iOS 16 trở lên.',
    'Nhấn giữ màn hình khóa > "Tùy chỉnh" > "Màn hình khóa".',
    'Chạm vùng tiện ích, chọn "Lời Bác Mỗi Ngày".',
  ];
  static const _androidLock = [
    'Phần lớn điện thoại Android không hỗ trợ widget màn hình khóa.',
    'Nếu máy có mục "Widget màn hình khóa" trong Cài đặt, hãy chọn "Lời Bác Mỗi Ngày".',
    'Nếu không, hãy dùng widget màn hình chính và bật thông báo hằng ngày.',
  ];
  static const _troubleshoot = [
    'Hệ điều hành quyết định thời điểm làm mới widget; có thể chậm vài phút đến vài giờ.',
    'Tắt chế độ tiết kiệm pin quá mức cho ứng dụng nếu widget thường xuyên trễ.',
    'Mở ứng dụng một lần để làm mới ngay.',
    'Sau khi khởi động lại máy, widget sẽ tự cập nhật lại.',
  ];
}

class _Guide extends StatelessWidget {
  final String title;
  final List<String> steps;
  const _Guide({required this.title, required this.steps});

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: Text(title),
      children: [
        for (var i = 0; i < steps.length; i++)
          ListTile(dense: true, leading: CircleAvatar(radius: 12, child: Text('${i + 1}')), title: Text(steps[i])),
      ],
    );
  }
}
