import 'package:flutter/material.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config.dart';
import '../core/vn_time.dart';

/// Settings và Favorites lưu cục bộ, tách khỏi Content (DEC-DS-013).
/// Không đồng bộ cloud (DEC-UJ-003, UJ-008).
class SettingsStore {
  static const _kTheme = 'settings.theme';
  static const _kRollover = 'settings.rolloverMinutes';
  static const _kNotifEnabled = 'settings.notifEnabled';
  static const _kNotifMinutes = 'settings.notifMinutes';
  static const _kOnboarded = 'settings.onboarded';
  static const _kFavorites = 'favorites.v1'; // danh sách "id|epochMs"
  static const _kLastUpdateCheck = 'content.lastUpdateCheck';
  static const _kPinDay = 'daily.pinDay';
  static const _kPinId = 'daily.pinId';

  final SharedPreferences _p;
  SettingsStore._(this._p);

  static Future<SettingsStore> open() async => SettingsStore._(await SharedPreferences.getInstance());

  /// Nạp lại khi chạy ở isolate nền (dữ liệu có thể đổi từ isolate UI).
  Future<void> reload() => _p.reload();

  ThemeMode get themeMode => ThemeMode.values.byName(_p.getString(_kTheme) ?? ThemeMode.system.name);
  Future<void> setThemeMode(ThemeMode m) => _p.setString(_kTheme, m.name);

  int get rolloverMinutes => _p.getInt(_kRollover) ?? AppConfig.defaultRolloverMinutes;
  Future<void> setRolloverMinutes(int v) => _p.setInt(_kRollover, v);

  /// Opt-in: mặc định tắt cho tới khi người dùng đồng ý (DEC-NTF-003).
  bool get notificationsEnabled => _p.getBool(_kNotifEnabled) ?? false;
  Future<void> setNotificationsEnabled(bool v) => _p.setBool(_kNotifEnabled, v);

  int get notificationMinutes => _p.getInt(_kNotifMinutes) ?? AppConfig.defaultNotificationMinutes;
  Future<void> setNotificationMinutes(int v) => _p.setInt(_kNotifMinutes, v);

  bool get onboarded => _p.getBool(_kOnboarded) ?? false;
  Future<void> setOnboarded(bool v) => _p.setBool(_kOnboarded, v);

  DateTime? get lastUpdateCheck {
    final v = _p.getInt(_kLastUpdateCheck);
    return v == null ? null : DateTime.fromMillisecondsSinceEpoch(v, isUtc: true);
  }

  Future<void> setLastUpdateCheck(DateTime t) => _p.setInt(_kLastUpdateCheck, t.millisecondsSinceEpoch);

  ({CalendarDay day, String quoteId})? get pin {
    final d = _p.getString(_kPinDay);
    final id = _p.getString(_kPinId);
    if (d == null || id == null) return null;
    return (day: CalendarDay.parse(d), quoteId: id);
  }

  Future<void> setPin(CalendarDay day, String id) async {
    await _p.setString(_kPinDay, day.iso);
    await _p.setString(_kPinId, id);
  }

  /// Favorites: id -> thời điểm lưu (để sắp xếp, DEC-PER-010).
  Map<String, DateTime> get favorites {
    final raw = _p.getStringList(_kFavorites) ?? const [];
    return {
      for (final e in raw)
        e.split('|')[0]: DateTime.fromMillisecondsSinceEpoch(int.parse(e.split('|')[1]), isUtc: true),
    };
  }

  Future<void> setFavorites(Map<String, DateTime> favs) => _p.setStringList(
        _kFavorites,
        [for (final e in favs.entries) '${e.key}|${e.value.millisecondsSinceEpoch}'],
      );

  /// Reset cấu hình: giữ nội dung và favorites (DEC-PER-012, DS-19).
  Future<void> resetSettings() async {
    for (final k in [_kTheme, _kRollover, _kNotifEnabled, _kNotifMinutes, _kOnboarded]) {
      await _p.remove(k);
    }
  }

  /// Xóa favorites riêng (DS-19).
  Future<void> clearFavorites() => _p.remove(_kFavorites);
}
