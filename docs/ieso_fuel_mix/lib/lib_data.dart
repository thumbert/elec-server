import 'package:collection/collection.dart';
import 'package:ieso_fuel_mix/settings.dart';
import 'package:timezone/timezone.dart';

typedef Trace = Map<String, dynamic>;
typedef Layout = Map<String, dynamic>;

void makeTraces(List<Map<String, Object?>> rows) {
  traces.clear();
  final grouped = groupBy(rows, (row) {
    final parts = <String>[];
    if (splitByType) {
      parts.add(row['zone_ptid']?.toString() ?? 'All types');
    }
    return parts.isEmpty ? 'Total' : parts.join(' / ');
  });

  for (final entry in grouped.entries) {
    final values = entry.value;
    traces.add({
      'x': values.map((row) {
        return (row['hour_beginning'] as TZDateTime).toIso8601String();
      }).toList(),
      'y': values.map((row) => row['mw']).toList(),
      'name': entry.key,
      'mode': 'lines',
    });
  }
}

void makeLayout() {
  layout = {
    'title': {'text': 'IESO generation'},
    'xaxis': {
      'title': {'text': 'Hour beginning'},
    },
    'yaxis': {
      'title': {'text': 'MW'},
      'tickformat': '\$,.0f',
    },
    'hovermode': 'closest',
    'height': 500,
    'margin': {'l': 70, 'r': 20, 't': 60, 'b': 60},
  };
}
