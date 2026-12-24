import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

@JS('duckdbQuery')
external JSPromise<JSString> _duckdbQuery(JSString sql);

const _pageSize = 30;
const _columns = <String>[
  'as_of',
  'application_number',
  'company1',
  'station',
  'equipment_type',
  'equipment_description',
  'voltage',
  'planned_start',
  'planned_end',
  'actual_start',
  'actual_end',
  'status',
  'request_type',
  'is_economic',
  'is_overrun',
];

Future<List<Map<String, Object?>>> query(String sql) async {
  final response = (await _duckdbQuery(sql.toJS).toDart).toDart;
  return (jsonDecode(response) as List<Object?>).cast<Map<String, Object?>>();
}

String sqlString(String value) => "'${value.replaceAll("'", "''")}'";

void main() async {
  final form = web.document.querySelector('#filters') as web.HTMLFormElement;
  final asOf = web.document.querySelector('#as-of') as web.HTMLSelectElement;
  final company =
      web.document.querySelector('#company') as web.HTMLSelectElement;
  final status = web.document.querySelector('#status') as web.HTMLSelectElement;
  final equipment =
      web.document.querySelector('#equipment') as web.HTMLSelectElement;
  final voltage =
      web.document.querySelector('#voltage') as web.HTMLSelectElement;
  final station =
      web.document.querySelector('#station') as web.HTMLInputElement;
  final apply = web.document.querySelector('#apply') as web.HTMLButtonElement;
  final reset = web.document.querySelector('#reset') as web.HTMLButtonElement;
  final pagination =
      web.document.querySelector('#pagination') as web.HTMLElement;
  final previousPage =
      web.document.querySelector('#previous-page') as web.HTMLButtonElement;
  final nextPage =
      web.document.querySelector('#next-page') as web.HTMLButtonElement;
  final pageLabel = web.document.querySelector('#page-label')!;
  final rows = web.document.querySelector('#outage-rows') as web.Element;
  final resultStatus = web.document.querySelector('#result-status')!;
  final error = web.document.querySelector('#error') as web.HTMLDivElement;
  var queryNumber = 0;
  var page = 0;

  void addOptions(
    web.HTMLSelectElement select,
    Iterable<String> values, {
    String Function(String)? label,
  }) {
    for (final value in values) {
      final option =
          web.document.createElement('option') as web.HTMLOptionElement;
      option.value = value;
      option.textContent = label?.call(value) ?? value;
      select.append(option);
    }
  }

  void clearRows() {
    rows.textContent = '';
  }

  void showError(Object exception) {
    error.removeAttribute('hidden');
    error.textContent = 'Unable to query the outage database: $exception';
    resultStatus.textContent = 'Query failed';
    print(exception);
  }

  web.Element cell(Object? value, {String? className}) {
    final element = web.document.createElement('td');
    if (className != null) element.className = className;
    element.textContent = value?.toString() ?? '—';
    return element;
  }

  void renderRows(List<Map<String, Object?>> data) {
    clearRows();
    if (data.isEmpty) {
      final row = web.document.createElement('tr');
      final empty =
          web.document.createElement('td') as web.HTMLTableCellElement;
      empty.className = 'has-text-centered py-6 has-text-grey';
      empty.colSpan = _columns.length;
      empty.textContent = 'No outages match these filters.';
      row.append(empty);
      rows.append(row);
      return;
    }

    for (final record in data) {
      final row = web.document.createElement('tr');
      for (final column in _columns) {
        final value = record[column];
        final className = switch (column) {
          'voltage' => 'has-text-right',
          'is_economic' || 'is_overrun' => 'has-text-centered',
          _ => null,
        };
        final displayed = switch (column) {
          'company1' => [
            record['company1'],
            record['company2'],
          ].whereType<String>().where((item) => item.isNotEmpty).join(' / '),
          'is_economic' || 'is_overrun' => value == true ? 'Yes' : 'No',
          _ => value,
        };
        row.append(cell(displayed, className: className));
      }
      rows.append(row);
    }
  }

  Future<void> loadRows() async {
    final currentQuery = ++queryNumber;
    error.setAttribute('hidden', '');
    resultStatus.textContent = 'Querying outages...';
    apply.classList.add('is-loading');

    final filters = <String>["as_of = DATE ${sqlString(asOf.value)}"];
    if (company.value.isNotEmpty) {
      filters.add(
        '(company1 = ${sqlString(company.value)} OR '
        'company2 = ${sqlString(company.value)})',
      );
    }
    if (status.value.isNotEmpty) {
      filters.add('status = ${sqlString(status.value)}');
    }
    if (equipment.value.isNotEmpty) {
      filters.add('equipment_type = ${sqlString(equipment.value)}');
    }
    if (voltage.value.isNotEmpty) {
      filters.add('voltage = ${int.parse(voltage.value)}');
    }
    if (station.value.trim().isNotEmpty) {
      final value = sqlString('%${station.value.trim()}%');
      filters.add(
        '(station ILIKE $value OR equipment_description ILIKE $value)',
      );
    }
    final where = filters.join(' AND ');
    final select =
        '''
SELECT
  strftime(as_of, '%Y-%m-%d') AS as_of,
  application_number,
  company1,
  company2,
  station,
  equipment_type::VARCHAR AS equipment_type,
  equipment_description,
  voltage,
  strftime(planned_start, '%Y-%m-%d %H:%M %z') AS planned_start,
  strftime(planned_end, '%Y-%m-%d %H:%M %z') AS planned_end,
  strftime(actual_start, '%Y-%m-%d %H:%M %z') AS actual_start,
  strftime(actual_end, '%Y-%m-%d %H:%M %z') AS actual_end,
  status::VARCHAR AS status,
  request_type,
  is_economic,
  is_overrun
FROM outages_st
WHERE $where
ORDER BY planned_start, company1, station
LIMIT $_pageSize
OFFSET ${page * _pageSize}
''';

    try {
      final results = await Future.wait([
        query(select),
        query('SELECT count(*)::BIGINT AS count FROM outages_st WHERE $where'),
      ]);
      if (currentQuery != queryNumber) return;
      final data = results.first;
      final total = int.parse('${results.last.first['count']}');
      renderRows(data);
      final pageCount = total == 0 ? 1 : (total + _pageSize - 1) ~/ _pageSize;
      final first = total == 0 ? 0 : page * _pageSize + 1;
      final last = (page * _pageSize + data.length).clamp(0, total);
      resultStatus.textContent =
          '$first–$last of $total outage${total == 1 ? '' : 's'}';
      pageLabel.textContent = 'Page ${page + 1} of $pageCount';
      previousPage.disabled = page == 0;
      nextPage.disabled = page >= pageCount - 1;
      pagination.removeAttribute('hidden');
    } catch (exception) {
      if (currentQuery == queryNumber) showError(exception);
    } finally {
      if (currentQuery == queryNumber) apply.classList.remove('is-loading');
    }
  }

  void setControlsEnabled(bool enabled) {
    for (final control in [
      asOf,
      company,
      status,
      equipment,
      voltage,
      station,
      apply,
      reset,
    ]) {
      if (enabled) {
        control.removeAttribute('disabled');
      } else {
        control.setAttribute('disabled', '');
      }
    }
  }

  form.addEventListener(
    'submit',
    ((web.Event event) {
      event.preventDefault();
      page = 0;
      loadRows();
    }).toJS,
  );
  reset.addEventListener(
    'click',
    ((web.Event event) {
      asOf.selectedIndex = 0;
      company.selectedIndex = 0;
      status.selectedIndex = 0;
      equipment.selectedIndex = 0;
      voltage.selectedIndex = 0;
      station.value = '';
      page = 0;
      loadRows();
    }).toJS,
  );
  previousPage.addEventListener(
    'click',
    ((web.Event event) {
      if (page == 0) return;
      page--;
      loadRows();
    }).toJS,
  );
  nextPage.addEventListener(
    'click',
    ((web.Event event) {
      page++;
      loadRows();
    }).toJS,
  );

  try {
    final options = await Future.wait([
      query(
        "SELECT strftime(as_of, '%Y-%m-%d') AS value "
        'FROM outages_st GROUP BY as_of ORDER BY as_of DESC',
      ),
      query(
        'SELECT company AS value FROM ('
        'SELECT company1 AS company FROM outages_st UNION '
        'SELECT company2 AS company FROM outages_st'
        ') WHERE company IS NOT NULL ORDER BY company',
      ),
      query(
        'SELECT DISTINCT status::VARCHAR AS value '
        'FROM outages_st ORDER BY value',
      ),
      query(
        'SELECT DISTINCT equipment_type::VARCHAR AS value '
        'FROM outages_st ORDER BY value',
      ),
      query(
        'SELECT DISTINCT voltage::VARCHAR AS value '
        'FROM outages_st ORDER BY voltage',
      ),
    ]);
    final values = options
        .map(
          (rows) =>
              rows.map((row) => row['value']?.toString()).whereType<String>(),
        )
        .toList();
    addOptions(asOf, values[0]);
    addOptions(company, values[1]);
    addOptions(status, values[2]);
    addOptions(equipment, values[3]);
    addOptions(voltage, values[4], label: (value) => '$value kV');
    setControlsEnabled(true);
    await loadRows();
  } catch (exception) {
    setControlsEnabled(false);
    showError(exception);
  }
}
