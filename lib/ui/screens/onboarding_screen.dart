import 'package:flutter/material.dart';

import '../../background/widget_bridge.dart';
import '../app_state.dart';

/// Onboarding tối đa 3 bước, bỏ qua được (DEC-UJ-002, DEC-PER-013).
class OnboardingScreen extends StatefulWidget {
  final bool replay;
  const OnboardingScreen({super.key, this.replay = false});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
  int _page = 0;

  Future<void> _finish() async {
    if (widget.replay) {
      Navigator.of(context).pop();
    } else {
      await AppScope.of(context).completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final pages = [
      const _Step(
        icon: Icons.wb_sunny_outlined,
        title: 'Mỗi ngày một lời dạy',
        body: 'Lời dạy được kiểm chứng nguồn, đọc được cả khi không có mạng.',
      ),
      _Step(
        icon: Icons.widgets_outlined,
        title: 'Đặt widget ra màn hình',
        body: 'Đọc lời dạy mỗi ngày mà không cần mở ứng dụng.',
        action: FutureBuilder<bool>(
          future: WidgetBridge.isPinSupported(),
          builder: (_, snap) => snap.data == true
              ? OutlinedButton(onPressed: WidgetBridge.requestPin, child: const Text('Thêm widget'))
              : const Text('Xem hướng dẫn chi tiết tại tab Widget.', textAlign: TextAlign.center),
        ),
      ),
      _Step(
        icon: Icons.notifications_outlined,
        title: 'Nhắc đọc mỗi ngày (tùy chọn)',
        body: 'Một thông báo im lặng lúc 06:00. Có thể đổi giờ hoặc tắt trong Cài đặt.',
        action: OutlinedButton(
          onPressed: s.settings.notificationsEnabled
              ? null
              : () async {
                  await s.setNotificationsEnabled(true);
                  if (mounted) setState(() {});
                },
          child: Text(s.settings.notificationsEnabled ? 'Đã bật' : 'Bật thông báo'),
        ),
      ),
    ];
    final last = _page == pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(alignment: Alignment.topRight, child: TextButton(onPressed: _finish, child: const Text('Bỏ qua'))),
            Expanded(
              child: PageView(controller: _pc, onPageChanged: (i) => setState(() => _page = i), children: pages),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Text('${_page + 1}/${pages.length}'),
                  const Spacer(),
                  FilledButton(
                    onPressed: last
                        ? _finish
                        : () => _pc.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
                    child: Text(last ? 'Bắt đầu' : 'Tiếp'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Widget? action;
  const _Step({required this.icon, required this.title, required this.body, this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 72, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 24),
          Text(title, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text(body, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 24), action!],
        ],
      ),
    );
  }
}
