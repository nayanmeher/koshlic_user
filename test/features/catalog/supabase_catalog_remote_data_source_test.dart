import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'package:koshilc_user/features/catalog/domain/entities/product_query.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Runs the data source against a local HTTP server and checks the requests
/// it makes, so the filters are tested as PostgREST will read them.
void main() {
  late HttpServer server;
  late SupabaseClient client;
  late SupabaseCatalogRemoteDataSource source;
  late List<HttpRequest> requests;
  late (int, Object, int) Function(HttpRequest request) respond;

  setUp(() async {
    requests = [];
    respond = (_) => (200, <Object>[], 0);
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      requests.add(request);
      final (status, body, total) = respond(request);
      request.response
        ..statusCode = status
        ..headers.contentType = ContentType.json
        ..headers.set('content-range', '0-0/$total')
        ..write(jsonEncode(body));
      await request.response.close();
    });
    client = SupabaseClient(
      'http://127.0.0.1:${server.port}',
      'publishable-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    source = SupabaseCatalogRemoteDataSource(client);
  });
  tearDown(() async {
    await client.dispose();
    await server.close(force: true);
  });

  Map<String, List<String>> params([int index = 0]) =>
      requests[index].uri.queryParametersAll;

  test('lists a page with every scope and filter applied', () async {
    respond = (_) => (
      200,
      [
        {'id': 'p-1'},
      ],
      31,
    );
    final page = await source.getProducts(
      const ProductQuery(
        categoryId: 'cat',
        vendorId: 'ven',
        editId: 'edt',
        searchText: ' pasapalli  silk ',
        sort: ProductSort.priceLowToHigh,
        page: 2,
        pageSize: 12,
        filter: ProductFilter(
          minPricePaise: 100050,
          maxPricePaise: 500000,
          fabrics: {'Cotton', 'Mulberry Silk'},
          colours: {'Maroon'},
          vendorIds: {'ven'},
        ),
      ),
    );
    expect(page.totalCount, 31);
    expect(page.rows.single['id'], 'p-1');

    expect(requests.single.uri.path, '/rest/v1/catalog_products');
    expect(requests.single.headers.value('prefer'), contains('count=exact'));
    final query = params();
    expect(query['category_path'], ['cs.{"cat"}']);
    expect(query['edit_ids'], ['cs.{"edt"}']);
    expect(query['vendor_id'], ['eq.ven', 'in.("ven")']);
    expect(query['search_text'], ['ilike.%pasapalli%', 'ilike.%silk%']);
    expect(query['base_price'], ['gte.1000.5', 'lte.5000.0']);
    expect(query['fabric'], ['in.("Cotton","Mulberry Silk")']);
    expect(query['colours'], ['ov.{"Maroon"}']);
    expect(query['offset'], ['24']);
    expect(query['limit'], ['12']);
    expect(query['order']!.single, startsWith('base_price.asc'));
    expect(query['order']!.single, contains('id.asc'));
  });

  test('a page past the end is empty, with the current total', () async {
    respond = (request) => request.uri.queryParameters['offset'] == '24'
        ? (416, {'code': 'PGRST103', 'message': 'out of range'}, 0)
        : (200, <Object>[], 20);
    final page = await source.getProducts(const ProductQuery(page: 2));
    expect(page.rows, isEmpty);
    expect(page.totalCount, 20);
  });

  test('search text is matched literally', () async {
    await source.getSuggestionRows(r'50%_a*\');
    expect(params()['search_text'], [r'ilike.%50\%\_a_\\%']);
  });

  test('asks only for rows customers may see', () async {
    await source.getVendors(featuredOnly: true);
    await source.getCategories();
    await source.getBanners();
    await source.getSeasonalEdits();
    expect(params()['status'], ['eq.approved']);
    expect(params()['is_featured'], ['eq.true']);
    for (final index in [1, 2, 3]) {
      expect(params(index)['is_active'], ['eq.true']);
    }
  });

  test('an unknown or malformed id gives null; other errors throw', () async {
    expect(await source.getProduct('missing'), isNull);
    respond = (_) => (400, {'code': '22P02', 'message': 'invalid uuid'}, 0);
    expect(await source.getVendor('not-a-uuid'), isNull);
    respond = (_) => (400, {'code': '42P01', 'message': 'no table'}, 0);
    expect(source.getVendor('v'), throwsA(isA<PostgrestException>()));
  });

  test('builds public photo URLs', () {
    expect(
      source.productImageUrl('v-1/p-1/1.webp'),
      endsWith('/storage/v1/object/public/product-images/v-1/p-1/1.webp'),
    );
  });
}
