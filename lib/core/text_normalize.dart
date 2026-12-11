/// Chuẩn hóa tiếng Việt để tìm kiếm có dấu / không dấu (DEC-MAF-005).
class TextNormalize {
  TextNormalize._();

  static const _groups = {
    'a': 'àáạảãâầấậẩẫăằắặẳẵ',
    'e': 'èéẹẻẽêềếệểễ',
    'i': 'ìíịỉĩ',
    'o': 'òóọỏõôồốộổỗơờớợởỡ',
    'u': 'ùúụủũưừứựửữ',
    'y': 'ỳýỵỷỹ',
    'd': 'đ',
  };

  static final Map<int, String> _map = {
    for (final e in _groups.entries)
      for (final r in e.value.runes) r: e.key,
  };

  /// Chữ thường, bỏ dấu, gộp khoảng trắng. Ký tự tổ hợp (NFD) cũng bị loại.
  static String fold(String input) {
    final sb = StringBuffer();
    for (final r in input.toLowerCase().runes) {
      if (r >= 0x0300 && r <= 0x036F) continue; // combining diacritics
      sb.write(_map[r] ?? String.fromCharCode(r));
    }
    return sb.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
