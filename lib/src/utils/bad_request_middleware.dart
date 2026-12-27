import 'package:collection/collection.dart';
import 'package:date/date.dart';
import 'package:elec/elec.dart';
import 'package:elec_server/client/utilities/ct_supplier_backlog_rates.dart';
import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';
import 'package:timezone/timezone.dart';

final _log = Logger('Bad request');

/// Return a 400 response with the reason if an argument of the route can't be
/// parsed, e.g. if `int.parse('ct')` fails.  Any other error is still a 500.
Middleware badRequest() =>
    (innerHandler) => (request) async {
      try {
        return await innerHandler(request);
      } catch (e) {
        // The wrong input can also come from the database.  It is an argument
        // only if parsing this argument alone fails for the same reason.
        final reason = _reason(e);
        final argument = request.url.path
            .split('/')
            .expand((x) => [x, ...x.split(',')])
            .firstWhereOrNull((x) => _failures(x).contains(reason));
        if (argument == null) rethrow;
        _log.warning('${request.method} ${request.requestedUri.path}: $reason');
        return Response.badRequest(body: 'Can\'t parse $argument: $reason');
      }
    };

/// Try the parsers that the routes use on [argument], return why they fail.
Iterable<String> _failures(String argument) sync* {
  for (final parse in <Function(String)>[
    int.parse,
    Date.parse,
    Month.parse,
    (x) => Term.parse(x, UTC),
    Bucket.parse,
    Utility.parse,
  ]) {
    try {
      parse(argument);
    } catch (e) {
      yield _reason(e);
    }
  }
}

/// A ParserException, e.g. from [Month.parse], doesn't print its input.
String _reason(Object e) => e is FormatException
    ? '${FormatException(e.message, e.source, e.offset)}'
    : '$e';
