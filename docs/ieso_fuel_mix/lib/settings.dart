import 'package:date/date.dart';
import 'package:ieso_fuel_mix/lib_data.dart';
import 'package:timezone/timezone.dart';

Term term = getDefaultTerm();

String? fuelType;
/// split the chart by fuel type?
bool splitByType = false;

/// What the query to the db returns
List<Map<String, Object?>> rows = [];
List<Trace> traces = [];
Layout layout = {};


const pageSize = 15;

final tz = getLocation('America/New_York');
Term getDefaultTerm() {
  var currentMonth = Month.current(location: tz);
  var startMonth = currentMonth.subtract(3);
  return(Term(startMonth.startDate, currentMonth.endDate));
}