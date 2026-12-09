import 'package:flutter_test/flutter_test.dart';
import 'package:netsales/core/domain/value_object.dart';

void main() {
  group('ValueObject', () {
    test('compares nested values and produces matching hash codes', () {
      const first = _SampleValue(
        7,
        [
          'alpha',
          3,
          {
            'nested': [true, 9],
          },
        ],
        {'north', 'south'},
      );
      const second = _SampleValue(
        7,
        [
          'alpha',
          3,
          {
            'nested': [true, 9],
          },
        ],
        {'south', 'north'},
      );

      expect(first, equals(second));
      expect(first.hashCode, second.hashCode);
    });

    test('preserves list order when comparing nested collections', () {
      const first = _SampleValue(7, ['alpha', 'beta'], {'north'});
      const second = _SampleValue(7, ['beta', 'alpha'], {'north'});

      expect(first, isNot(equals(second)));
    });

    test('compares maps independent of insertion order', () {
      const first = _SampleValue(7, [], {'north', 'south'});
      const second = _SampleValue(7, [], {'south', 'north'});

      expect(first, equals(second));
      expect(first.hashCode, second.hashCode);
    });

    test('requires matching runtime types', () {
      const first = _SampleValue(7, [], {'north'});
      const second = _OtherSampleValue(7);

      expect(first, isNot(equals(second)));
    });
  });
}

class _SampleValue extends ValueObject {
  const _SampleValue(this.id, this.details, this.tags);

  final int id;
  final List<Object?> details;
  final Set<String> tags;

  @override
  List<Object?> get props => [id, details, tags];
}

class _OtherSampleValue extends ValueObject {
  const _OtherSampleValue(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}
