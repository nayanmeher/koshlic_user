import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/utils/current_then_changes.dart';

void main() {
  test(
    'starts with the current value and keeps a change made at once',
    () async {
      final changes = StreamController<int>.broadcast();
      var value = 1;
      final seen = <int>[];
      final subscription = currentThenChanges(
        () => value,
        changes.stream,
      ).listen(seen.add);
      value = 2;
      changes.add(2); // no microtask gap before this change
      await pumpEventQueue();
      expect(seen, [1, 2]);
      await subscription.cancel();
      expect(changes.hasListener, isFalse);
    },
  );
}
