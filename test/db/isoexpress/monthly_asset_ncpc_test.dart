import 'package:elec_server/client/isoexpress/monthly_asset_ncpc.dart'
    as client;
import 'package:elec_server/src/db/lib_prod_dbs.dart';
import 'package:logging/logging.dart';
import 'package:reduct/reduct.dart';
import 'package:test/test.dart';
import 'package:dotenv/dotenv.dart' as dotenv;
import 'package:timezone/data/latest.dart';

Future<void> tests() async {
  group('Client tests for /isone/monthly_asset_ncpc', () {
    test('Query records test', () async {
      final records = await client.queryRecords(
        filter: client.QueryFilter(),
        accessToken: dotenv.env['BUST_TOKEN'],
        limit: 5,
        rootUrl: dotenv.env['RUST_SERVER']!,
      );
      expect(records.length, 5);
    });
  });
}

void generateCode() {
  final sql = '''
CREATE TABLE IF NOT EXISTS ncpc_credits (
    month INTEGER NOT NULL,
    zone_ptid INTEGER NOT NULL,
    asset_id INTEGER NOT NULL,
    asset_name VARCHAR NOT NULL,
    asset_type ENUM(
        'GENERATOR',
        'DEMAND RESPONSE RESOURCE',
        'ASSET RELATED DEMAND'
    ) NOT NULL,
    market ENUM(
        'DA',
        'RT'
    ) NOT NULL,
    ncpc_credit DECIMAL(9, 2) NOT NULL,
);
''';
  final generator = CodeGenerator(
    sql,
    timezoneName: 'America/New_York',
    apiRoute: '/isone/monthly_asset_ncpc',
    onlyFilters: ['asset_id', 'month'],
  );
  print(generator.generateCode(Language.rust));
  print(generator.generateHtmlDocs());
  print(generator.generateCode(Language.dart));
}

Future<void> main() async {
  initializeTimeZones();
  DbProd();
  dotenv.load('.env/prod.env');
  // await tests();

  Logger.root.level = Level.WARNING;
  Logger.root.onRecord.listen((record) {
    print('${record.level.name}: ${record.time}: ${record.message}');
  });

  generateCode();
}
