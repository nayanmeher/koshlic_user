import 'dart:async';

/// A stream that starts with [current] and then repeats [changes].
///
/// It listens to [changes] as soon as it is listened to, so a change made
/// right after subscribing is never missed. An `async*` generator would only
/// subscribe after its first value is delivered, and a broadcast stream drops
/// anything added in that gap.
Stream<T> currentThenChanges<T>(T Function() current, Stream<T> changes) {
  late final StreamController<T> controller;
  StreamSubscription<T>? subscription;
  controller = StreamController<T>(
    onListen: () {
      controller.add(current());
      subscription = changes.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );
    },
    onPause: () => subscription?.pause(),
    onResume: () => subscription?.resume(),
    onCancel: () => subscription?.cancel(),
  );
  return controller.stream;
}
