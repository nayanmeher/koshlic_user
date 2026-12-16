import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/utils/account_synced.dart';

void main() {
  late StreamController<String?> users;
  late Map<String, List<int>> accounts;
  late List<(String, List<int>)> loads;
  Object? loadError;

  setUp(() {
    users = StreamController<String?>.broadcast(sync: true);
    accounts = {
      'a': [1],
      'b': [9],
    };
    loads = [];
    loadError = null;
  });
  tearDown(() => users.close());

  AccountSynced<List<int>> create({String? userId}) => AccountSynced(
    empty: const [],
    load: (id, guest) async {
      loads.add((id, guest));
      if (loadError case final error?) throw error;
      return accounts[id] = [...guest, ...accounts[id]!];
    },
    userId: userId,
    userIdChanges: users.stream,
  );

  Future<void> add(
    AccountSynced<List<int>> synced,
    int item, {
    Future<void> Function()? save,
  }) => synced.change(
    (items) => [item, ...items],
    (_) => save?.call() ?? Future.value(),
  );

  (List<List<int>>, List<Object>) follow(AccountSynced<List<int>> synced) {
    final values = <List<int>>[];
    final errors = <Object>[];
    final subscription = synced.watch().listen(values.add, onError: errors.add);
    addTearDown(subscription.cancel);
    return (values, errors);
  }

  test('a guest keeps changes in memory and never loads or saves', () async {
    final synced = create();
    final (values, _) = follow(synced);
    await add(synced, 5, save: () => fail('a guest has no account'));
    await pumpEventQueue();
    expect(values, [
      <int>[],
      [5],
    ]);
    expect(loads, isEmpty);
  });

  test('a signed-in customer sees nothing until the account loads', () async {
    final synced = create(userId: 'a');
    final (values, _) = follow(synced);
    follow(synced);
    await pumpEventQueue();
    expect(values, [
      [1],
    ]);
    expect(loads, hasLength(1), reason: 'listeners share one load');
  });

  test('signing in merges the guest value once, without a blank', () async {
    final synced = create();
    final (values, _) = follow(synced);
    await add(synced, 5);
    users.add('a');
    await pumpEventQueue();
    expect(values, [
      <int>[],
      [5],
      [5, 1],
    ]);
    users.add('a'); // A refreshed session.
    await pumpEventQueue();
    expect(loads.single.$1, 'a');
    expect(loads.single.$2, [5]);
  });

  test('a failed merge keeps the guest value for the retry', () async {
    final synced = create();
    final (values, errors) = follow(synced);
    await add(synced, 5);
    loadError = Exception('offline');
    users.add('a');
    await pumpEventQueue();
    expect(errors, hasLength(1));
    await expectLater(synced.ready(), throwsException);

    loadError = null;
    follow(synced); // What the retry button does.
    await pumpEventQueue();
    expect(values.last, [5, 1]);
  });

  test('signing out clears the device, not the account', () async {
    final synced = create(userId: 'a');
    final (values, _) = follow(synced);
    await pumpEventQueue();
    users.add(null);
    await pumpEventQueue();
    expect(values.last, isEmpty);
    expect(accounts['a'], [1]);

    users.add('b');
    await pumpEventQueue();
    expect(values.last, [9], reason: "nothing of A's reaches B");
  });

  test('a reply for the previous customer is dropped', () async {
    final slow = Completer<List<int>>();
    final synced = AccountSynced<List<int>>(
      empty: const [],
      load: (id, _) => id == 'a' ? slow.future : Future.value([9]),
      userId: 'a',
      userIdChanges: users.stream,
    );
    final (values, _) = follow(synced);
    final ready = synced.ready();
    users.add('b');
    slow.complete([1]);
    await ready;
    await pumpEventQueue();
    expect(synced.value, [9]);
    expect(values, isNot(contains([1])));
  });

  test('a change shows at once and saves run one at a time', () async {
    final synced = create(userId: 'a');
    await synced.ready();
    final first = Completer<void>();
    final saved = <int>[];
    final one = add(synced, 2, save: () => first.future);
    final two = add(synced, 3, save: () async => saved.add(3));
    expect(synced.value, [3, 2, 1]);
    await pumpEventQueue();
    expect(saved, isEmpty);
    first.complete();
    await Future.wait([one, two]);
    expect(saved, [3]);
    expect(synced.value, [3, 2, 1]);
  });

  test('refresh reads the account again, after saves still running', () async {
    final synced = create(userId: 'a');
    await synced.ready();
    final slow = Completer<void>();
    final saving = add(synced, 2, save: () => slow.future);
    final refreshing = synced.refresh();
    await pumpEventQueue();
    expect(loads, hasLength(1), reason: 'waits for the save');
    accounts['a'] = [2, 7];
    slow.complete();
    await Future.wait([saving, refreshing]);
    expect(loads.last.$2, isEmpty);
    expect(synced.value, [2, 7]);
  });

  test('a failed refresh keeps the value, and a guest has none', () async {
    final synced = create(userId: 'a');
    await synced.ready();
    loadError = Exception('offline');
    await expectLater(synced.refresh(), throwsException);
    expect(synced.value, [1]);

    final guest = create();
    await add(guest, 5);
    await guest.refresh();
    expect(guest.value, [5]);
  });

  test('a failed save undoes only its own change', () async {
    final synced = create(userId: 'a');
    await synced.ready();
    final (values, _) = follow(synced);
    final failing = add(synced, 2, save: () async => throw Exception('no'));
    final fine = add(synced, 3);
    await expectLater(failing, throwsException);
    await fine;
    await pumpEventQueue();
    expect(synced.value, [3, 1]);
    expect(values.last, [3, 1]);
  });
}
