import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

import 'models.dart';

enum PackOrigin { current, backup, bundled }

/// Kho nội dung cục bộ (DR-021, DR-023):
/// - `current.json`: bản đang dùng; `backup.json`: một bản dự phòng (DEC-DS-018).
/// - Thứ tự nạp: current -> backup -> gói đóng sẵn trong app (DEC-DS-016).
/// - Cài đặt nguyên tử: ghi file tạm, kiểm tra, rồi rename.
class ContentRepository {
  static const bundledAsset = 'assets/content/bundled_pack.json';

  ContentPack? _pack;
  PackOrigin? _origin;

  ContentPack get pack => _pack!;
  PackOrigin get origin => _origin!;

  Future<Directory> _dir() async {
    // Application Support: vùng riêng của app (DEC-PS-008). Không phải Documents.
    final base = await getApplicationSupportDirectory();
    final d = Directory('${base.path}/content');
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  Future<ContentPack> load() async {
    final dir = await _dir();
    for (final (name, origin) in [('current.json', PackOrigin.current), ('backup.json', PackOrigin.backup)]) {
      final f = File('${dir.path}/$name');
      if (await f.exists()) {
        try {
          final bytes = await f.readAsBytes();
          _pack = ContentPack.fromJson(jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>, sizeBytes: bytes.length);
          _origin = origin;
          return _pack!;
        } catch (_) {
          // Hỏng -> thử bản kế tiếp (recovery).
        }
      }
    }
    final raw = await rootBundle.loadString(bundledAsset);
    _pack = ContentPack.fromJson(jsonDecode(raw) as Map<String, dynamic>, sizeBytes: utf8.encode(raw).length);
    _origin = PackOrigin.bundled;
    return _pack!;
  }

  /// Cài gói mới đã được xác thực. Gói hiện tại trở thành dự phòng.
  Future<ContentPack> install(List<int> packJsonBytes) async {
    final parsed = ContentPack.fromJson(
      jsonDecode(utf8.decode(packJsonBytes)) as Map<String, dynamic>,
      sizeBytes: packJsonBytes.length,
    );
    final dir = await _dir();
    final tmp = File('${dir.path}/incoming.tmp');
    await tmp.writeAsBytes(packJsonBytes, flush: true);

    final current = File('${dir.path}/current.json');
    final backup = File('${dir.path}/backup.json');
    if (await current.exists()) {
      if (await backup.exists()) await backup.delete();
      await current.rename(backup.path);
    }
    await tmp.rename(current.path);

    _pack = parsed;
    _origin = PackOrigin.current;
    return parsed;
  }
}
