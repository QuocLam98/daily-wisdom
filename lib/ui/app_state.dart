import 'dart:async';

import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

import '../background/background_sync.dart';
import '../background/notification_service.dart';
import '../background/widget_bridge.dart';
import '../core/config.dart';
import '../core/text_normalize.dart';
import '../core/vn_time.dart';
import '../data/content_repository.dart';
import '../data/content_updater.dart';
import '../data/models.dart';
import '../data/settings_store.dart';
import '../domain/daily_scheduler.dart';

class AppState extends ChangeNotifier {
  final SettingsStore settings;
  final ContentRepository repo;
  final ContentUpdater updater;
  final navigatorKey = GlobalKey<NavigatorState>();

  late DailyScheduler _scheduler;
  late Map<String, DateTime> _favorites;
  UpdateOffer? pendingUpdate;
  String? _pendingDeepLinkId;

  AppState._(this.settings, this.repo, this.updater);

  static Future<AppState> bootstrap() async {
    final settings = await SettingsStore.open();
    final repo = ContentRepository();
    await repo.load();
    final s = AppState._(settings, repo, ContentUpdater(repo, settings));
    s._favorites = settings.favorites;

    await WidgetBridge.init();
    await NotificationService.init(onTap: s.openQuote);
    await s._resync();
    unawaited(BackgroundSync.registerPeriodic());

    // Deep link khi app được mở từ widget / thông báo.
    s._pendingDeepLinkId = _idFromUri(await HomeWidget.initiallyLaunchedFromHomeWidget()) ??
        await NotificationService.launchPayload();
    HomeWidget.widgetClicked.listen((uri) {
      final id = _idFromUri(uri);
      if (id != null) s.openQuote(id);
    });

    unawaited(s.checkForUpdate(manual: false));
    return s;
  }

  static String? _idFromUri(Uri? uri) {
    if (uri == null || uri.scheme != AppConfig.deepLinkScheme || uri.host != 'quote') return null;
    return uri.pathSegments.isEmpty ? null : uri.pathSegments.first;
  }

  /// Gọi một lần sau khi khung UI dựng xong.
  String? takePendingDeepLink() {
    final id = _pendingDeepLinkId;
    _pendingDeepLinkId = null;
    return id;
  }

  ContentPack get pack => repo.pack;
  CalendarDay get today => VnTime.effectiveDay(DateTime.now(), settings.rolloverMinutes);
  Quote get todayQuote => _scheduler.quoteFor(today);
  DailyScheduler get scheduler => _scheduler;

  Future<void> _resync() async {
    _scheduler = await BackgroundSync.buildScheduler(pack, settings);
    await BackgroundSync.syncAll(pack: pack, settings: settings);
    notifyListeners();
  }

  /// Khi app trở lại foreground: ngày có thể đã đổi.
  Future<void> onResumed() => _resync();

  // ---------- Điều hướng ----------
  void openQuote(String id) {
    navigatorKey.currentState?.pushNamed('/quote', arguments: id);
  }

  // ---------- Khám phá / tìm kiếm ----------
  List<Quote> search(String query, {String? topicId}) {
    final q = TextNormalize.fold(query);
    return pack.active.where((x) {
      if (topicId != null && x.topic != topicId) return false;
      if (q.isEmpty) return true;
      return TextNormalize.fold('${x.text} ${x.source} ${x.tags.join(' ')}').contains(q);
    }).toList();
  }

  /// "Đọc tiếp" trong khám phá – không đổi daily (DEC-UJ-005).
  Quote? nextAfter(String id) {
    final list = pack.active;
    final i = list.indexWhere((q) => q.id == id);
    if (i < 0 || list.length < 2) return null;
    return list[(i + 1) % list.length];
  }

  // ---------- Favorites ----------
  bool isFavorite(String id) => _favorites.containsKey(id);

  /// Danh sách favorites mới nhất trước. Câu bị thu hồi vẫn trả id để UI giải thích.
  List<String> get favoriteIds {
    final e = _favorites.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return [for (final x in e) x.key];
  }

  Future<void> toggleFavorite(String id) async {
    if (_favorites.remove(id) == null) _favorites[id] = DateTime.now().toUtc();
    await settings.setFavorites(_favorites);
    notifyListeners();
  }

  Future<void> clearFavorites() async {
    _favorites = {};
    await settings.clearFavorites();
    notifyListeners();
  }

  // ---------- Settings ----------
  Future<void> setThemeMode(ThemeMode m) async {
    await settings.setThemeMode(m);
    notifyListeners();
  }

  Future<void> setRolloverMinutes(int v) async {
    await settings.setRolloverMinutes(v);
    await _resync();
  }

  /// Trả về false nếu OS từ chối quyền -> UI hướng dẫn vào Settings hệ thống.
  Future<bool> setNotificationsEnabled(bool v) async {
    if (v && !await NotificationService.requestPermission()) {
      await settings.setNotificationsEnabled(false);
      notifyListeners();
      return false;
    }
    await settings.setNotificationsEnabled(v);
    await _resync();
    return true;
  }

  Future<void> setNotificationMinutes(int v) async {
    await settings.setNotificationMinutes(v);
    await _resync();
  }

  Future<void> completeOnboarding() async {
    await settings.setOnboarded(true);
    notifyListeners();
  }

  Future<void> resetSettings() async {
    await settings.resetSettings();
    await settings.setOnboarded(true);
    await _resync();
  }

  // ---------- Cập nhật nội dung ----------
  bool checking = false;

  Future<Object> checkForUpdate({required bool manual}) async {
    checking = true;
    notifyListeners();
    try {
      final r = await updater.check(manual: manual);
      if (r is UpdateOffer) pendingUpdate = r;
      return r;
    } finally {
      checking = false;
      notifyListeners();
    }
  }

  Future<void> applyUpdate() async {
    final offer = pendingUpdate;
    if (offer == null) return;
    await updater.apply(offer);
    pendingUpdate = null;
    await _resync();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
