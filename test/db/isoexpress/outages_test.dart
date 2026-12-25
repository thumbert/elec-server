import 'package:dotenv/dotenv.dart' as dotenv;
import 'package:elec_server/client/isoexpress/outages.dart'
    as client;
import 'package:reduct/reduct.dart';
import 'package:test/test.dart';
import 'package:timezone/data/latest.dart';

Future<void> tests() async {
  group('Client tests for /isone/transmission_outages/short_term', () {
    test('Query records test', () async {
      final records = await client.queryRecords(
        filter: client.QueryFilter(),
        limit: 5,
        accessToken: dotenv.env['BUST_TOKEN'],
        rootUrl: dotenv.env['RUST_SERVER']!,
      );
      expect(records.length, 5);
    });
  });
}

void generateCode() {
  final sql = '''
CREATE TABLE IF NOT EXISTS outages (
    as_of DATE NOT NULL,
    application_number INT64 NOT NULL,
    company1 VARCHAR NOT NULL,
    company2 VARCHAR,
    station VARCHAR,
    equipment_type ENUM('Breaker', 'Line', 'PowerTransformer') NOT NULL,
    equipment_description VARCHAR,
    voltage INTEGER NOT NULL,
    planned_start TIMESTAMPTZ NOT NULL,
    planned_end TIMESTAMPTZ NOT NULL,
    actual_start TIMESTAMPTZ,
    actual_end TIMESTAMPTZ,
    status ENUM('Approved', 'Implemented', 'Interim Approved', 'Negotiate', 'Study', 'Submitted') NOT NULL,
    request_type VARCHAR NOT NULL,
    is_economic BOOLEAN,
    is_overrun BOOLEAN
);
''';
  final generator = CodeGenerator(
    sql,
    timezoneName: 'America/New_York',
    apiRoute: '/isone/transmission/outages/short_term',
    onlyFilters: [
      'station',
      'equipment_type',
      'equipment_description',
      'planned_start',
      'planned_end',
    ],
  );
  print(generator.generateCode(Language.rust));
  print(generator.generateHtmlDocs());
  print(generator.generateCode(Language.dart));
}

Future<void> main() async {
  initializeTimeZones();
  // generateCode();

  dotenv.load('.env/prod.env');
  await tests();
}
