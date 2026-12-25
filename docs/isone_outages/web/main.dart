import 'dart:convert';
import 'dart:js_interop';

import 'package:isone_outages/settings.dart';
import 'package:web/web.dart' as web;

@JS('duckdbQuery')
external JSPromise<JSString> _duckdbQuery(JSString sql);

Future<List<Map<String, Object?>>> query(String sql) async {
  final response = (await _duckdbQuery(sql.toJS).toDart).toDart;
  return (jsonDecode(response) as List<Object?>).cast<Map<String, Object?>>();
}

String sqlString(String value) => "'${value.replaceAll("'", "''")}'";

void main() async {
  final form = web.document.querySelector('#filters') as web.HTMLFormElement;
  final asOfControl =
      web.document.querySelector('#as-of') as web.HTMLInputElement;
  final asOfSortControl =
      web.document.querySelector('#as-of-sort') as web.HTMLButtonElement;
  final asOfHeader = web.document.querySelector('#as-of-header')!;
  final company =
      web.document.querySelector('#company') as web.HTMLSelectElement;
  final status = web.document.querySelector('#status') as web.HTMLSelectElement;
  final equipment =
      web.document.querySelector('#equipment') as web.HTMLSelectElement;
  final voltage =
      web.document.querySelector('#voltage') as web.HTMLSelectElement;
  final plannedStartControl =
      web.document.querySelector('#planned-start') as web.HTMLInputElement;
  final actualStartControl =
      web.document.querySelector('#actual-start') as web.HTMLInputElement;
  final plannedStartSortControl = web.document.querySelector(
    '#planned-start-sort',
  ) as web.HTMLButtonElement;
  final plannedStartHeader = web.document.querySelector(
    '#planned-start-header',
  )!;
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
  final copyCsv =
      web.document.querySelector('#copy-csv') as web.HTMLButtonElement;
  final copyStatus = web.document.querySelector('#copy-status')!;
  final error = web.document.querySelector('#error') as web.HTMLDivElement;
  var queryNumber = 0;
  var page = 0;
  var controlsEnabled = false;
  var csv = '';
  final defaultAsOf = asOf!.toIso8601String().substring(0, 10);

  void updateAsOfSortControl() {
    final canSort = asOfControl.value.isEmpty;
    final descending = asOfSort == 'DESC';
    asOfSortControl.textContent = canSort
        ? 'As of ${descending ? '↓' : '↑'}'
        : 'As of';
    if (canSort) {
      asOfSortControl.setAttribute(
        'aria-label',
        'As of sorted ${descending ? 'descending' : 'ascending'}; '
            'activate to reverse order',
      );
      asOfHeader.setAttribute(
        'aria-sort',
        descending ? 'descending' : 'ascending',
      );
      if (controlsEnabled) asOfSortControl.removeAttribute('disabled');
    } else {
      asOfSortControl.removeAttribute('aria-label');
      asOfHeader.removeAttribute('aria-sort');
      asOfSortControl.setAttribute('disabled', '');
    }
  }

  void updatePlannedStartSortControl() {
    final descending = plannedStartSort == 'DESC';
    plannedStartSortControl.textContent =
        'Planned start ${descending ? '↓' : '↑'}';
    plannedStartSortControl.setAttribute(
      'aria-label',
      'Planned start sorted ${descending ? 'descending' : 'ascending'}; '
          'activate to reverse order',
    );
    plannedStartHeader.setAttribute(
      'aria-sort',
      descending ? 'descending' : 'ascending',
    );
  }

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

  String csvValue(Object? value) {
    final text = value?.toString() ?? '';
    final escaped = text.replaceAll('"', '""');
    return '"$escaped"';
  }

  Object? displayedValue(Map<String, Object?> record, String column) {
    return switch (column) {
      'company1' => [
        record['company1'],
        record['company2'],
      ].whereType<String>().where((item) => item.isNotEmpty).join(' / '),
      'is_economic' || 'is_overrun' => record[column] == true ? 'Yes' : 'No',
      _ => record[column],
    };
  }

  void renderRows(List<Map<String, Object?>> data) {
    clearRows();
    csv = '';
    copyCsv.disabled = data.isEmpty;
    if (data.isEmpty) {
      final row = web.document.createElement('tr');
      final empty =
          web.document.createElement('td') as web.HTMLTableCellElement;
      empty.className = 'has-text-centered py-6 has-text-grey';
      empty.colSpan = columns.length;
      empty.textContent = 'No outages match these filters.';
      row.append(empty);
      rows.append(row);
      return;
    }

    for (final record in data) {
      final row = web.document.createElement('tr');
      for (final column in columns) {
        final className = switch (column) {
          'voltage' => 'has-text-right',
          'is_economic' || 'is_overrun' => 'has-text-centered',
          _ => null,
        };
        row.append(cell(displayedValue(record, column), className: className));
      }
      rows.append(row);
    }
    final headers = [
      'As of',
      'Application',
      'Company',
      'Station',
      'Equipment',
      'Description',
      'kV',
      'Planned start',
      'Planned end',
      'Actual start',
      'Actual end',
      'Status',
      'Request type',
      'Economic',
      'Overrun',
    ];
    csv = [
      headers.map(csvValue).join(','),
      for (final record in data)
        columns
            .map((column) => csvValue(displayedValue(record, column)))
            .join(','),
    ].join('\r\n');
  }

  Future<void> loadRows() async {
    final currentQuery = ++queryNumber;
    error.setAttribute('hidden', '');
    resultStatus.textContent = 'Querying outages...';
    apply.classList.add('is-loading');

    asOf = asOfControl.value.isEmpty ? null : DateTime.parse(asOfControl.value);
    plannedStart = plannedStartControl.value.isEmpty
        ? null
        : DateTime.parse(plannedStartControl.value);
    actualStart = actualStartControl.value.isEmpty
        ? null
        : DateTime.parse(actualStartControl.value);
    asOfSort = asOfSort == 'ASC' ? 'ASC' : 'DESC';
    plannedStartSort = plannedStartSort == 'DESC' ? 'DESC' : 'ASC';

    final filters = <String>[];
    if (asOfControl.value.isNotEmpty) {
      filters.add("as_of = DATE ${sqlString(asOfControl.value)}");
    }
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
    if (plannedStartControl.value.isNotEmpty) {
      filters.add(
        "planned_start AT TIME ZONE 'America/New_York' = "
        "TIMESTAMP ${sqlString('${plannedStartControl.value} 00:00')}",
      );
    }
    if (actualStartControl.value.isNotEmpty) {
      filters.add(
        "actual_start AT TIME ZONE 'America/New_York' = "
        "TIMESTAMP ${sqlString('${actualStartControl.value} 00:00')}",
      );
    }
    if (station.value.trim().isNotEmpty) {
      final value = sqlString('%${station.value.trim()}%');
      filters.add(
        '(station ILIKE $value OR equipment_description ILIKE $value)',
      );
    }
    final where = filters.isEmpty ? 'TRUE' : filters.join(' AND ');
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
ORDER BY as_of $asOfSort, planned_start $plannedStartSort, company1, station
LIMIT $pageSize
OFFSET ${page * pageSize}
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
      final pageCount = total == 0 ? 1 : (total + pageSize - 1) ~/ pageSize;
      final first = total == 0 ? 0 : page * pageSize + 1;
      final last = (page * pageSize + data.length).clamp(0, total);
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
    controlsEnabled = enabled;
    for (final control in [
      asOfControl,
      asOfSortControl,
      company,
      status,
      equipment,
      voltage,
      plannedStartControl,
      actualStartControl,
      plannedStartSortControl,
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
    updateAsOfSortControl();
  }

  asOfControl.addEventListener(
    'input',
    ((web.Event event) {
      updateAsOfSortControl();
    }).toJS,
  );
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
      asOfControl.value = defaultAsOf;
      company.selectedIndex = 0;
      status.selectedIndex = 0;
      equipment.selectedIndex = 0;
      voltage.selectedIndex = 0;
      plannedStartControl.value = '';
      actualStartControl.value = '';
      asOfSort = 'DESC';
      plannedStartSort = 'ASC';
      updateAsOfSortControl();
      updatePlannedStartSortControl();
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
  asOfSortControl.addEventListener(
    'click',
    ((web.Event event) {
      asOfSort = asOfSort == 'ASC' ? 'DESC' : 'ASC';
      updateAsOfSortControl();
      page = 0;
      loadRows();
    }).toJS,
  );
  plannedStartSortControl.addEventListener(
    'click',
    ((web.Event event) {
      plannedStartSort = plannedStartSort == 'ASC' ? 'DESC' : 'ASC';
      updatePlannedStartSortControl();
      page = 0;
      loadRows();
    }).toJS,
  );
  copyCsv.addEventListener(
    'click',
    ((web.Event event) async {
      copyStatus.textContent = '';
      try {
        await web.window.navigator.clipboard.writeText(csv).toDart;
        copyStatus.textContent = 'Copied';
      } catch (exception) {
        copyStatus.textContent = 'Copy failed';
        print(exception);
      }
    }).toJS,
  );

  try {
    final options = await Future.wait([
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
    asOfControl.value = defaultAsOf;
    updateAsOfSortControl();
    updatePlannedStartSortControl();
    addOptions(company, values[0]);
    addOptions(status, values[1]);
    addOptions(equipment, values[2]);
    addOptions(voltage, values[3], label: (value) => '$value kV');
    setControlsEnabled(true);
    await loadRows();
  } catch (exception) {
    setControlsEnabled(false);
    showError(exception);
  }
}
