// import 'package:dotenv/dotenv.dart' as dotenv;
// import 'package:elec_server/src/db/lib_prod_archives.dart';
// import 'package:elec_server/src/db/lib_prod_dbs.dart';
import 'package:reduct/reduct.dart';
// import 'package:test/test.dart';
import 'package:timezone/data/latest.dart';

// Future<void> tests(String rootUrl) async {
//   var archive = getIsoneAraBidOfferArchive();
//   group('ARA BidOffer archive tests:', () {
//     test('read file for 2024-01', () async {
//       var file = archive.getFilename(Month.utc(2024, 1));
//       var data = archive.processJsonFile(file);
//       expect(data.length, 454);
//       var xs = data.where((e) => e.maskedResourceId == 52995).toList();
//       expect(xs.length, 5);
//       var segments = xs.map((e) => e.segment).toList();
//       segments.sort();
//       expect(segments, [0, 1, 2, 3, 4]);
//     });
//   });
// }

void generateCode() {
  final sql = '''
CREATE TABLE IF NOT EXISTS outages_st (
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
    status ENUM('Approved', 'Implemented', 'Interim Approved', 'Study') NOT NULL,
    request_type VARCHAR NOT NULL,
    is_economic BOOLEAN,
    is_overrun BOOLEAN
);
''';
  final generator = CodeGenerator(
    sql,
    timezoneName: 'America/New_York',
    apiRoute: '/isone/transmission_outages/short_term',
  );
  print(generator.generateCode(Language.rust));
  print(generator.generateHtmlDocs());
  print(generator.generateCode(Language.dart));
}

Future<void> main() async {
  initializeTimeZones();
  generateCode();


  // dotenv.load('.env/prod.env');
  // DbProd();
  // await tests(dotenv.env['ROOT_URL']!);

}
