import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/utils/date_formatter.dart';
import 'package:koshilc_user/core/utils/uuid.dart';

void main() {
  test('randomUuid makes distinct version 4 UUIDs', () {
    final ids = List.generate(50, (_) => randomUuid());
    expect(ids.toSet(), hasLength(50));
    final v4 = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );
    expect(ids, everyElement(matches(v4)));
  });

  test('dates read as day, month and year', () {
    expect(DateFormatter.format(DateTime(2026, 12, 16)), '16 Dec 2026');
    expect(DateFormatter.format(DateTime(2027)), '1 Jan 2027');
  });
}
