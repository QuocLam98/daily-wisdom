import 'package:daily_wisdom/core/text_normalize.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fold removes Vietnamese diacritics and đ', () {
    expect(TextNormalize.fold('Cần, Kiệm, Liêm, Chính'), 'can, kiem, liem, chinh');
    expect(TextNormalize.fold('ĐOÀN KẾT'), 'doan ket');
    expect(TextNormalize.fold('  học   tập '), 'hoc tap');
  });

  test('fold handles decomposed (NFD) input', () {
    expect(TextNormalize.fold('học'), 'hoc');
  });
}
