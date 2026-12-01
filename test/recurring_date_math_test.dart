import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_sense/utils/recurring.dart';

// The occurrence a payment made today counts as (#39), month ends included.
void main() {
  DateTime? last(String f, DateTime anchor, DateTime day) => lastOccurrence(f, anchor, day);

  test('monthly on the 31st: the shorter months take their last day', () {
    final a = DateTime(2026, 1, 31);
    expect(last('monthly', a, DateTime(2026, 3, 30)), DateTime(2026, 2, 28));
    expect(last('monthly', a, DateTime(2026, 3, 31)), DateTime(2026, 3, 31));
    expect(last('monthly', a, DateTime(2026, 5, 15)), DateTime(2026, 4, 30));
  });

  test('weekly and every two weeks keep their weekday', () {
    final a = DateTime(2026, 11, 2); // a Monday
    expect(last('weekly', a, DateTime(2026, 11, 22)), DateTime(2026, 11, 16));
    expect(last('weekly', a, DateTime(2026, 11, 23)), DateTime(2026, 11, 23));
    expect(last('biweekly', a, DateTime(2026, 11, 29)), DateTime(2026, 11, 16));
  });

  test('quarterly and yearly, Feb 29 included', () {
    expect(last('quarterly', DateTime(2026, 1, 15), DateTime(2026, 12, 1)), DateTime(2026, 10, 15));
    expect(last('yearly', DateTime(2024, 2, 29), DateTime(2026, 3, 1)), DateTime(2026, 2, 28));
    expect(last('yearly', DateTime(2024, 2, 29), DateTime(2028, 2, 29)), DateTime(2028, 2, 29));
  });

  test('before the first occurrence there is none', () {
    expect(last('monthly', DateTime(2026, 12, 5), DateTime(2026, 12, 1)), isNull);
    expect(last('monthly', DateTime(2026, 12, 5), DateTime(2026, 12, 5)), DateTime(2026, 12, 5));
  });

  test('the occurrence after one is the next', () {
    expect(occurrenceAfter('monthly', DateTime(2026, 1, 31), DateTime(2026, 2, 28)), DateTime(2026, 3, 31));
  });
}
