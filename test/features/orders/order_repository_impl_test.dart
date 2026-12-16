import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/error/failures.dart';
import 'package:koshilc_user/features/auth/domain/entities/auth_user.dart';
import 'package:koshilc_user/features/orders/data/datasources/order_remote_data_source.dart';
import 'package:koshilc_user/features/orders/data/repositories/order_repository_impl.dart';
import 'package:koshilc_user/features/orders/domain/entities/order.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../../helpers/fake_auth_repository.dart';

const _row = {
  'id': 'o-1',
  'order_number': 'KSH-100001',
  'status': 'pending',
  'created_at': '2026-12-16T10:00:00+00:00',
  'subtotal': 4499.5,
  'shipping_fee': 0,
  'total': 4499.50,
  'shipping_address': {
    'label': null,
    'full_name': 'Asha Meher',
    'phone': '9876543210',
    'line1': '12 Weavers Lane',
    'line2': null,
    'landmark': null,
    'city': 'Sambalpur',
    'state': 'Odisha',
    'postal_code': '768001',
    'country': 'IN',
  },
  'order_items': [
    {
      'id': 'l-1',
      'product_id': null,
      'product_name': 'Maroon Bandha Cotton Saree',
      'variant_label': 'Maroon',
      'vendor_name': 'Sonepur Silk Looms',
      'unit_price': 2249.75,
      'quantity': 2,
    },
  ],
};

/// Runs the repository and its Supabase data source against a local HTTP
/// server, so the requests and error bodies are the real ones.
void main() {
  late HttpServer server;
  late SupabaseClient client;
  late OrderRepositoryImpl repository;
  late List<(Uri, String)> requests;
  late (int, Object) response;

  setUp(() async {
    requests = [];
    response = (200, <Object>[_row]);
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      requests.add((request.uri, await utf8.decodeStream(request)));
      request.response
        ..statusCode = response.$1
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(response.$2));
      await request.response.close();
    });
    client = SupabaseClient(
      'http://${server.address.host}:${server.port}',
      'anon-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    repository = OrderRepositoryImpl(
      SupabaseOrderRemoteDataSource(client),
      FakeAuthRepository(signedInAs: const AuthUser(id: 'user-1')),
    );
  });
  tearDown(() async {
    await client.dispose();
    await server.close(force: true);
  });

  Future<String> place() => repository.placeOrder(
    addressId: 'a-1',
    expectedTotalPaise: 449950,
    requestId: 'r-1',
  );

  test('reads only the customer\'s own orders, newest first', () async {
    final order = (await repository.getOrders()).single;
    expect(order.number, 'KSH-100001');
    expect(order.status, OrderStatus.pending);
    expect(order.totalPaise, 449950);
    expect(order.lines.single.totalPaise, 449950);
    expect(order.address.city, 'Sambalpur');
    expect(order.itemCount, 2);

    final query = requests.single.$1.queryParameters;
    expect(requests.single.$1.path, '/rest/v1/orders');
    expect(query['user_id'], 'eq.user-1');
    expect(query['order'], startsWith('created_at.desc'));
  });

  test('an order that is not theirs is not found', () async {
    expect((await repository.getOrder('o-1')).id, 'o-1');
    expect(requests.single.$1.queryParameters['id'], 'eq.o-1');
    response = (200, <Object>[]);
    await expectLater(
      repository.getOrder('o-2'),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('places an order through place_order', () async {
    response = (200, 'o-1');
    expect(await place(), 'o-1');
    final (uri, body) = requests.single;
    expect(uri.path, '/rest/v1/rpc/place_order');
    expect(jsonDecode(body), {
      'p_address_id': 'a-1',
      'p_expected_total_paise': 449950,
      'p_request_id': 'r-1',
    });
  });

  test('explains why an order was refused', () async {
    for (final (reason, words) in [
      ('total_changed', 'has changed'),
      ('bag_empty', 'no longer available'),
      ('address_not_found', 'choose another'),
    ]) {
      response = (400, {'code': 'P0001', 'message': reason});
      await expectLater(
        place(),
        throwsA(
          isA<Failure>().having((f) => f.message, 'message', contains(words)),
        ),
      );
    }
    response = (500, {'code': 'XX000', 'message': 'boom'});
    await expectLater(
      place(),
      throwsA(
        isA<ServerFailure>().having(
          (f) => f.message,
          'message',
          isNot(contains('boom')),
        ),
      ),
    );
  });

  test('a guest is asked to sign in', () {
    final guest = OrderRepositoryImpl(
      SupabaseOrderRemoteDataSource(client),
      FakeAuthRepository(),
    );
    expect(guest.getOrders(), throwsA(isA<AuthFailure>()));
    expect(requests, isEmpty);
  });
}
