import 'package:dotenv/dotenv.dart' as dotenv;
import 'package:test/test.dart';
import 'package:elec_server/client/caiso/ptid_table.dart';
import 'package:timezone/data/latest.dart';

Future<void> tests() async {
  group('Caiso ptid table Tests', () {
    test('get all locations', () async {
      var nodes = await queryRecords(
        rootUrl: dotenv.env['RUST_SERVER'] ?? '',
        accessToken: dotenv.env['BUST_TOKEN'] ?? '',
      );
      expect(nodes, isNotEmpty);
    });
  });
}

Future<void> main() async {
  initializeTimeZones();
  dotenv.load('.env/test.env');
  await tests();
}
