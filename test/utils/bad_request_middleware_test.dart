import 'dart:io';

import 'package:date/date.dart';
import 'package:elec_server/api/api_isone_ptids.dart';
import 'package:elec_server/api/isoexpress/api_isone_bindingconstraints.dart';
import 'package:elec_server/api/isoexpress/api_isone_monthly_asset_ncpc.dart';
import 'package:elec_server/api/marks/forward_marks.dart';
import 'package:elec_server/api/nyiso/api_nyiso_tcc_clearing_prices.dart';
import 'package:elec_server/api/utilities/api_ct_supplier_backlog_rates.dart';
import 'package:elec_server/api/weather/api_noaa_daily_summary.dart';
import 'package:elec_server/src/utils/bad_request_middleware.dart';
import 'package:elec_server/src/utils/cors_middleware.dart';
import 'package:http/http.dart' as http;
import 'package:mongo_dart/mongo_dart.dart' hide Month;
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:test/test.dart';
import 'package:timezone/data/latest.dart';

void tests() {
  group('Bad request middleware tests:', () {
    late HttpServer server;

    setUp(() async {
      // No need to open the db, a wrong argument fails before it is used.
      var db = Db('mongodb://127.0.0.1/test');
      var app = Router()
        ..mount('/ptids/v1/', ApiPtids(db).router.call)
        ..mount('/bc/v1/', BindingConstraints(db).router.call)
        ..mount('/monthly_asset_ncpc/v1/', ApiMonthlyAssetNcpc(db).router.call)
        ..mount('/tcc_prices/v1/', ApiNyisoTccClearingPrices(db).router.call)
        ..mount('/forward_marks/v1/', ForwardMarks(db).router.call)
        ..mount('/ct_rates/v1/', ApiCtSupplierBacklogRates(db).router.call)
        ..mount('/noaa_daily_summary/v1/', ApiNoaaDailySummary(db).router.call)
        ..get('/document/<id>', (Request request, String id) {
          return Response.ok(Month.parse('2023-xx').toString());
        });
      var handler = Pipeline()
          .addMiddleware(cors())
          .addMiddleware(badRequest())
          .addHandler(app.call);
      server = await io.serve(handler, 'localhost', 0);
    });
    tearDown(() async => await server.close());

    Future<http.Response> get(String path) =>
        http.get(Uri.parse('http://localhost:${server.port}$path'));

    const strip = '/forward_marks/v1/curveId/isone_energy_4000_da_lmp/term';
    const wrongArguments = {
      '/ptids/v1/ptid/ct': 'ct',
      '/ptids/v1/ptid/4001,4004': '4001,4004',
      '/tcc_prices/v1/ptids/61752,ct': 'ct',
      '/bc/v1/market/da/start/ct/end/2023-01-31': 'ct',
      '/bc/v1/market/da/start/1Jan123/end/2023-01-31': '1Jan123',
      '/monthly_asset_ncpc/v1/all/start/ct/end/2023-01': 'ct',
      '/monthly_asset_ncpc/v1/all/start/A23/end/2023-01': 'A23',
      '$strip/ct/bucket/5x16/start/2023-01-01/end/2023-01-31': 'ct',
      '$strip/Jan24/bucket/ct/start/2023-01-01/end/2023-01-31/values': 'ct',
      '/ct_rates/v1/utility/ct/start/2023-01/end/2023-02': 'ct',
      '/noaa_daily_summary/v1/stationId/BOS/start/ct/end/2023-01-31': 'ct',
    };
    wrongArguments.forEach((route, argument) {
      test('return a 400 for $route', () async {
        var res = await get(route);
        expect(res.statusCode, 400);
        expect(res.body, startsWith('Can\'t parse $argument: '));
        expect(res.headers['access-control-allow-origin'], '*');
      });
    });

    const otherErrors = {
      'a document in the db is wrong': '/document/4000',
      'the db is not open': '/ptids/v1/ptid/4004',
    };
    otherErrors.forEach((reason, route) {
      test('return a 500 if $reason', () async {
        var res = await get(route);
        expect(res.statusCode, 500);
        expect(res.body, 'Internal Server Error');
      });
    });
  });
}

void main() {
  initializeTimeZones();
  tests();
}
