import 'dart:async';

/// A customer's list (wishlist, bag) that belongs to whoever is signed in.
///
/// - Guest: the value lives in memory only.
/// - Signing in: [_load] merges the guest value into the account and returns
///   the result, which replaces it.
/// - Signed in: a change shows at once and is saved in the background, one
///   save at a time. If a save fails, only that change is undone.
/// - Signing out: the value is cleared from the device; the account keeps it.
class AccountSynced<T> {
  AccountSynced({
    required this._empty,
    required this._load,
    required String? userId,
    required Stream<String?> userIdChanges,
  }) : _userId = userId,
       _saved = _empty,
       _guest = _empty,
       _isLoaded = userId == null {
    // Lives as long as the app, like the repository that owns it.
    userIdChanges.listen(_setUser, onError: (_) {});
  }

  final T _empty;
  final Future<T> Function(String userId, T guest) _load;
  final _changes = StreamController<T>.broadcast();

  String? _userId;

  /// Goes up on every sign-in or sign-out, so late replies that belong to
  /// the previous customer can be told apart and dropped.
  int _session = 0;

  /// What the account holds (or, for a guest, the value itself).
  T _saved;

  /// What a guest had when they signed in, until the account has it.
  T _guest;

  /// Changes shown but not saved yet, oldest first.
  final List<T Function(T)> _unsaved = [];
  Future<void> _lastSave = Future.value();

  bool _isLoaded;
  Future<void>? _loading;

  /// The value with every change applied. Await [ready] before reading it.
  T get value => _unsaved.fold(_saved, (value, apply) => apply(value));

  /// Emits the value once it is loaded, then after every change. Listening
  /// again after an error retries the load.
  Stream<T> watch() {
    late final StreamController<T> controller;
    StreamSubscription<T>? subscription;
    controller = StreamController<T>(
      onListen: () {
        subscription = _changes.stream.listen(
          controller.add,
          onError: controller.addError,
        );
        if (_isLoaded) {
          controller.add(value);
        } else {
          ready().ignore(); // The result arrives through _changes.
        }
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  /// Completes once the signed-in customer's value is loaded; throws what
  /// the load threw.
  Future<void> ready() =>
      _isLoaded ? Future.value() : _loading ??= _loadAccount();

  /// Shows [apply] at once, then runs [save] for a signed-in customer.
  /// Throws what [save] threw, after undoing the change. Call after [ready].
  ///
  /// [apply] may run several times, on different values.
  Future<void> change(
    T Function(T) apply,
    Future<void> Function(String userId) save,
  ) async {
    final userId = _userId;
    if (userId == null) {
      _saved = apply(_saved);
      _changes.add(value);
      return;
    }
    final session = _session;
    _unsaved.add(apply);
    _changes.add(value);

    final saving = _lastSave.then((_) async {
      if (session == _session) await save(userId);
    });
    _lastSave = saving.then((_) {}, onError: (_) {});
    try {
      await saving;
      if (session != _session) return;
      _saved = apply(_saved);
      _unsaved.remove(apply);
    } catch (_) {
      if (session == _session) {
        _unsaved.remove(apply);
        _changes.add(value);
      }
      rethrow;
    }
  }

  /// Reads a signed-in customer's value from the account again, after any
  /// saves still running. Throws what the load threw, keeping the old value.
  Future<void> refresh() async {
    await ready();
    final userId = _userId;
    if (userId == null) return;
    final session = _session;
    final refreshing = _lastSave.then((_) async {
      if (session != _session) return;
      final loaded = await _load(userId, _empty);
      if (session != _session) return;
      _saved = loaded;
      _changes.add(value);
    });
    // Later saves wait for this, so it can't overwrite them.
    _lastSave = refreshing.then((_) {}, onError: (_) {});
    await refreshing;
  }

  Future<void> _loadAccount() async {
    final session = _session;
    try {
      final loaded = await Future.sync(() => _load(_userId!, _guest));
      if (session == _session) {
        _saved = loaded;
        _guest = _empty;
        _isLoaded = true;
        _loading = null;
        _changes.add(value);
      }
    } catch (error, stackTrace) {
      if (session == _session) {
        _loading = null;
        _changes.addError(error, stackTrace);
        rethrow;
      }
    }
    // The customer changed while this was loading: wait for the new one.
    if (session != _session) await ready();
  }

  void _setUser(String? userId) {
    if (userId == _userId) return; // E.g. a refreshed session.
    final wasGuest = _userId == null;
    _guest = wasGuest ? value : _empty;
    _userId = userId;
    _session++;
    _saved = _empty;
    _unsaved.clear();
    _lastSave = Future.value();
    _loading = null;
    _isLoaded = userId == null;
    // A guest's list stays on screen while it is merged into the account.
    if (!wasGuest) _changes.add(_empty);
    if (userId != null) ready().ignore();
  }
}
