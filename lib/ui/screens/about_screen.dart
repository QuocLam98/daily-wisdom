import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../app_state.dart';

/// Thông tin app, hướng dẫn, quyền riêng tư, nguồn (FR-020).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Giới thiệu')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(AppConfig.appName, style: t.headlineSmall),
          const Text('Mỗi ngày một lời dạy – Mỗi ngày một giá trị sống.'),
          const SizedBox(height: 8),
          Text('Nội dung: ${s.pack.contentVersion} (schema ${s.pack.schemaVersion})', style: t.bodySmall),
          const Divider(height: 32),
          Text('Quyền riêng tư', style: t.titleMedium),
          const SizedBox(height: 4),
          const Text(
            '• Không cần tài khoản, không thu thập dữ liệu cá nhân, không quảng cáo, không công cụ phân tích.\n'
            '• Cài đặt và danh sách yêu thích chỉ lưu trên thiết bị này; cài lại hoặc đổi máy sẽ bắt đầu lại.\n'
            '• Ứng dụng chỉ kết nối mạng để tải gói nội dung đã duyệt qua HTTPS.',
          ),
          const SizedBox(height: 8),
          const Text('Chính sách đầy đủ: ${AppConfig.privacyPolicyUrl}'),
          const Divider(height: 32),
          Text('Nguồn nội dung', style: t.titleMedium),
          const SizedBox(height: 4),
          const Text(
            'Mỗi lời dạy được trích từ nguồn công khai, ghi rõ tài liệu và vị trí, '
            'được tối thiểu hai người kiểm chứng phê duyệt trước khi xuất bản.',
          ),
          const Divider(height: 32),
          Text('Hỗ trợ', style: t.titleMedium),
          const Text('Email: ${AppConfig.supportEmail}'),
        ],
      ),
    );
  }
}
