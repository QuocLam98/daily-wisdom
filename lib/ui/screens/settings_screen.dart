import 'package:flutter/material.dart';

import '../../core/vn_time.dart';
import '../../data/content_repository.dart';
import '../../data/content_updater.dart';
import '../app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<int?> _pickTime(BuildContext context, int minutes) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    return t == null ? null : t.hour * 60 + t.minute;
  }

  Future<bool> _confirm(BuildContext context, String title, String body) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Hủy')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Đồng ý')),
          ],
        ),
      ) ??
      false;

  void _snack(BuildContext context, String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final st = s.settings;
    final notifEarly = st.notificationsEnabled && st.notificationMinutes < st.rolloverMinutes;

    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        children: [
          const _Header('Giao diện'),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: const Text('Chế độ hiển thị'),
            trailing: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('Hệ thống')),
                ButtonSegment(value: ThemeMode.light, label: Text('Sáng')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Tối')),
              ],
              selected: {st.themeMode},
              onSelectionChanged: (v) => s.setThemeMode(v.first),
            ),
          ),
          const _Header('Lời dạy mỗi ngày'),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Giờ chuyển lời dạy mới'),
            subtitle: const Text('Áp dụng cho ứng dụng, widget và thông báo (giờ Việt Nam)'),
            trailing: Text(VnTime.formatMinutes(st.rolloverMinutes)),
            onTap: () async {
              final v = await _pickTime(context, st.rolloverMinutes);
              if (v != null) await s.setRolloverMinutes(v);
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Thông báo hằng ngày'),
            subtitle: const Text('Một thông báo im lặng mỗi ngày'),
            value: st.notificationsEnabled,
            onChanged: (v) async {
              final ok = await s.setNotificationsEnabled(v);
              if (!ok && context.mounted) {
                _snack(context, 'Quyền thông báo đang tắt. Hãy bật trong Cài đặt hệ thống > Ứng dụng > Lời Bác Mỗi Ngày.');
              }
            },
          ),
          ListTile(
            enabled: st.notificationsEnabled,
            leading: const Icon(Icons.alarm),
            title: const Text('Giờ thông báo'),
            subtitle: notifEarly
                ? const Text('Giờ thông báo sớm hơn giờ chuyển: thông báo sẽ là lời dạy của ngày hôm trước.')
                : null,
            trailing: Text(VnTime.formatMinutes(st.notificationMinutes)),
            onTap: () async {
              final v = await _pickTime(context, st.notificationMinutes);
              if (v != null) await s.setNotificationMinutes(v);
            },
          ),
          const _Header('Kho nội dung'),
          ListTile(
            leading: const Icon(Icons.inventory_2_outlined),
            title: Text('Phiên bản ${s.pack.contentVersion}'),
            subtitle: Text('${s.pack.active.length} lời dạy · ${(s.pack.sizeBytes / 1024).toStringAsFixed(0)} KB · '
                '${switch (s.repo.origin) {
                  PackOrigin.current => 'bản đã cập nhật',
                  PackOrigin.backup => 'bản dự phòng',
                  PackOrigin.bundled => 'bản đóng gói sẵn',
                }}'),
          ),
          ListTile(
            leading: const Icon(Icons.sync),
            title: const Text('Kiểm tra cập nhật nội dung'),
            trailing: s.checking ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : null,
            onTap: s.checking
                ? null
                : () async {
                    final r = await s.checkForUpdate(manual: true);
                    if (!context.mounted) return;
                    _snack(context, switch (r) {
                      UpdateOffer() => 'Có nội dung mới – xem tại tab Hôm nay',
                      UpdateCheckResult.disabled => 'Kho cập nhật chưa được cấu hình',
                      UpdateCheckResult.upToDate => 'Nội dung đã là mới nhất',
                      UpdateCheckResult.offline => 'Không kết nối được. Nội dung hiện có vẫn dùng bình thường.',
                      UpdateCheckResult.invalid => 'Gói nội dung không hợp lệ, đã bỏ qua',
                      _ => '',
                    });
                  },
          ),
          const _Header('Dữ liệu'),
          ListTile(
            leading: const Icon(Icons.restart_alt),
            title: const Text('Đặt lại cài đặt'),
            subtitle: const Text('Giữ nguyên nội dung và danh sách yêu thích'),
            onTap: () async {
              if (await _confirm(context, 'Đặt lại cài đặt?', 'Giao diện, giờ chuyển và thông báo về mặc định.')) {
                await s.resetSettings();
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.bookmark_remove_outlined),
            title: const Text('Xóa danh sách yêu thích'),
            onTap: () async {
              if (await _confirm(context, 'Xóa yêu thích?', 'Không thể hoàn tác.')) await s.clearFavorites();
            },
          ),
          const _Header('Thông tin'),
          ListTile(
            leading: const Icon(Icons.school_outlined),
            title: const Text('Xem lại hướng dẫn'),
            onTap: () => Navigator.of(context).pushNamed('/onboarding'),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Giới thiệu, quyền riêng tư và nguồn'),
            onTap: () => Navigator.of(context).pushNamed('/about'),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
        child: Text(text, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600)),
      );
}
