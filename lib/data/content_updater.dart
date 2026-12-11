import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:http/http.dart' as http;

import '../core/config.dart';
import 'content_repository.dart';
import 'models.dart';
import 'settings_store.dart';

class UpdateOffer {
  final String contentVersion;
  final int sequence;
  final int quoteCount;
  final int sizeBytes;
  final List<int> _payload;
  UpdateOffer(this.contentVersion, this.sequence, this.quoteCount, this.sizeBytes, this._payload);
}

enum UpdateCheckResult { disabled, cooldown, upToDate, offline, invalid }

/// Cập nhật gói đầy đủ từ kho phân phối (DR-022), không backend nghiệp vụ (DEC-DS-005).
///
/// Định dạng phong bì (sinh bởi tools/content/sign-pack.mjs):
/// `{ "keyId": "k1", "payload": "<base64 JSON gói>", "signature": "<base64 Ed25519(payload bytes)>" }`
class ContentUpdater {
  final ContentRepository repo;
  final SettingsStore settings;
  final http.Client _client;

  ContentUpdater(this.repo, this.settings, {http.Client? client}) : _client = client ?? http.Client();

  bool get enabled => AppConfig.contentEndpoint.startsWith('https://') && AppConfig.trustedPublicKeys.isNotEmpty;

  /// Kiểm tra cập nhật. [manual] bỏ qua cooldown 24h (DEC-DS-006).
  /// Trả về [UpdateOffer] nếu có gói mới hợp lệ, ngược lại trả [UpdateCheckResult].
  Future<Object> check({required bool manual}) async {
    if (!enabled) return UpdateCheckResult.disabled;
    final last = settings.lastUpdateCheck;
    final now = DateTime.now().toUtc();
    if (!manual && last != null && now.difference(last) < AppConfig.updateCooldown) {
      return UpdateCheckResult.cooldown;
    }
    final http.Response res;
    try {
      res = await _client.get(Uri.parse(AppConfig.contentEndpoint)).timeout(const Duration(seconds: 20));
    } catch (_) {
      return UpdateCheckResult.offline; // offline không chặn chức năng cục bộ
    }
    await settings.setLastUpdateCheck(now);
    if (res.statusCode != 200) return UpdateCheckResult.offline;

    final List<int> payload;
    try {
      payload = await _verify(res.bodyBytes);
    } catch (_) {
      return UpdateCheckResult.invalid; // chống tamper (SEC-027)
    }
    final ContentPack incoming;
    try {
      incoming = ContentPack.fromJson(jsonDecode(utf8.decode(payload)) as Map<String, dynamic>, sizeBytes: payload.length);
    } catch (_) {
      return UpdateCheckResult.invalid;
    }
    if (incoming.sequence <= repo.pack.sequence) return UpdateCheckResult.upToDate;
    return UpdateOffer(incoming.contentVersion, incoming.sequence, incoming.active.length, payload.length, payload);
  }

  /// Người dùng xác nhận -> cài nguyên tử (DEC-DS-007, DEC-DS-008).
  Future<ContentPack> apply(UpdateOffer offer) => repo.install(offer._payload);

  Future<List<int>> _verify(List<int> envelopeBytes) async {
    final env = jsonDecode(utf8.decode(envelopeBytes)) as Map<String, dynamic>;
    final keyB64 = AppConfig.trustedPublicKeys[env['keyId']];
    if (keyB64 == null) throw StateError('keyId không tin cậy');
    final payload = base64Decode(env['payload'] as String);
    final sig = base64Decode(env['signature'] as String);
    final ok = await Ed25519().verify(
      payload,
      signature: Signature(sig, publicKey: SimplePublicKey(base64Decode(keyB64), type: KeyPairType.ed25519)),
    );
    if (!ok) throw StateError('Chữ ký không hợp lệ');
    return payload;
  }
}
