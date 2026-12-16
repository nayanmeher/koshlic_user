import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/core/network/supabase_guard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  Future<Object?> failureFor(Object error) async {
    try {
      await SupabaseGuard.run<void>(() async => throw error);
    } catch (failure) {
      return failure;
    }
    return null;
  }

  test('returns the result when the call succeeds', () async {
    expect(await SupabaseGuard.run(() async => 7), 7);
  });

  test('no connection and timeouts become NetworkFailure', () async {
    expect(await failureFor(const SocketException('x')), isA<NetworkFailure>());
    expect(await failureFor(TimeoutException('x')), isA<NetworkFailure>());
  });

  test('database errors become ServerFailure without the raw text', () async {
    final failure = await failureFor(
      const PostgrestException(message: 'relation "x" does not exist'),
    );
    expect(failure, isA<ServerFailure>());
    expect((failure! as Failure).message, isNot(contains('relation')));
  });

  test('a failure passes through; anything else is unexpected', () async {
    expect(await failureFor(const NotFoundFailure()), const NotFoundFailure());
    expect(await failureFor(StateError('x')), isA<UnexpectedFailure>());
  });
}
