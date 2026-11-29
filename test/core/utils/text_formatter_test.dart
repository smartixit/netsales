import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/utils/text_formatter.dart';

void main() {
  group('TextFormatter.mask', () {
    test('returns empty for null and empty input', () {
      expect(TextFormatter.mask(null), isEmpty);
      expect(TextFormatter.mask(''), isEmpty);
    });

    test('uses the default three leading and two trailing characters', () {
      expect(TextFormatter.mask('777123456'), '777****56');
    });

    test('supports a compact collapsed mask for identifiers', () {
      expect(
        TextFormatter.mask(
          '123456789012345678901234567890123456',
          startVisible: 6,
          endVisible: 4,
          maskChar: '...',
          collapseMask: true,
        ),
        '123456...3456',
      );
    });

    test('keeps expanded masking as the default', () {
      expect(
        TextFormatter.mask(
          '123456789012',
          startVisible: 2,
          endVisible: 2,
          maskChar: '.',
        ),
        '12........12',
      );
    });
  });

  group('TextFormatter.maskPhone', () {
    test('normalizes country codes and formatting before masking', () {
      expect(TextFormatter.maskPhone('+967 777 123 456'), '777***456');
      expect(TextFormatter.maskPhone('777-123-456'), '777***456');
      expect(TextFormatter.maskPhone('00967 (777) 123-456'), '777***456');
    });

    test('does not expose short or malformed values', () {
      expect(TextFormatter.maskPhone('123456'), '******');
      expect(TextFormatter.maskPhone('12-34'), '****');
      expect(TextFormatter.maskPhone('abc'), isEmpty);
      expect(TextFormatter.maskPhone(null), isEmpty);
    });
  });
}
