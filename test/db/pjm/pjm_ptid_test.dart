
import 'package:dotenv/dotenv.dart' as dotenv;
import 'package:reduct/reduct.dart';
import 'package:test/test.dart';
import 'package:timezone/data/latest.dart';
import 'package:elec_server/client/pjm/ptid_table.dart' as client;


Future<void> tests(String rootUrl) async {
  group('Client tests for /pjm/ptid_table', () {
    test('Query records test', () async {
      final records = await client.queryRecords(
        filter: client.QueryFilter(),
        limit: 5,
        rootUrl: rootUrl,
      );
      expect(records.length, 5);
    });
  });
}


void generateCode() {
  final sql = '''
CREATE TABLE IF NOT EXISTS ptid_table (
    ptid INT64 NOT NULL,
    name VARCHAR NOT NULL,
    node_type ENUM('aggregate', 'bus') NOT NULL,
    node_subtype ENUM('aggregate', 'ehv', 'ext', 'gen', 'hub', 'interface', 'load', 'residual_metered_edc', 'zone'),
    zone VARCHAR,
    voltage_level VARCHAR,
    effective_date DATE NOT NULL,
    termination_date DATE
);
''';
  final generator = CodeGenerator(
    sql,
    apiRoute: '/pjm/ptid_table',
    onlyFilters: ['node_subtype'],
  );
  print(generator.generateCode(Language.rust));
  print(generator.generateHtmlDocs());
  print(generator.generateCode(Language.dart));
}



void main() async {
  initializeTimeZones();
  dotenv.load('.env/prod.env');
  await tests(dotenv.env['RUST_SERVER']!);
  // generateCode();

}
