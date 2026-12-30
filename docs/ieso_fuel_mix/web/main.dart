// import 'dart:async';
// import 'dart:convert';
// import 'dart:js_interop';

// import 'package:ieso_fuel_mix/lib_data.dart';
// import 'package:ieso_fuel_mix/settings.dart';
// import 'package:plotly_dart/plotly_dart.dart';
// import 'package:web/web.dart' as web;

// @JS('duckdbQuery')
// external JSPromise<JSString> _duckdbQuery(JSString sql);

// const _resultColumns = <String>[
//   'month',
//   'zone_ptid',
//   'asset_name',
//   'ncpc_credit',
// ];

// const _resultHeaders = <String>['Month', 'Zone PTID', 'Asset', 'NCPC credit'];

// Future<List<Map<String, Object?>>> query(String sql) async {
//   final response = (await _duckdbQuery(sql.toJS).toDart).toDart;
//   return (jsonDecode(response) as List<Object?>).cast<Map<String, Object?>>();
// }

// String sqlString(String value) => "'${value.replaceAll("'", "''")}'";

// String monthValue(int month) {
//   final value = month.toString();
//   return '${value.substring(0, 4)}-${value.substring(4, 6)}';
// }

// int? parseMonth(String value) {
//   if (value.isEmpty) return null;
//   if (!RegExp(r'^\d{4}-\d{2}$').hasMatch(value)) {
//     throw FormatException('Month must use YYYY-MM format.');
//   }
//   final parts = value.split('-');
//   final month = int.parse(parts[1]);
//   if (month < 1 || month > 12) {
//     throw FormatException('Month must be between 01 and 12.');
//   }
//   return int.parse('${parts[0]}${parts[1]}');
// }

// String csvValue(Object? value) =>
//     '"${value?.toString().replaceAll('"', '""') ?? ''}"';

// String formatCurrency(Object? value) {
//   if (value == null) return '—';
//   final amount = num.parse(value.toString()).ceil().toString();
//   final formatted = amount.replaceAllMapped(
//     RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
//     (match) => '${match[1]},',
//   );
//   return '\$$formatted';
// }

// void main() async {
//   final form = web.document.querySelector('#filters') as web.HTMLFormElement;
//   final fromMonthControl =
//       web.document.querySelector('#start-month') as web.HTMLInputElement;
//   final endMonthControl =
//       web.document.querySelector('#end-month') as web.HTMLInputElement;
//   final zonePtidControl =
//       web.document.querySelector('#zone-ptid') as web.HTMLSelectElement;
//   final assetNameControl =
//       web.document.querySelector('#asset-name') as web.HTMLSelectElement;
//   final assetTypeControl =
//       web.document.querySelector('#asset-type') as web.HTMLSelectElement;
//   final marketControl =
//       web.document.querySelector('#market') as web.HTMLSelectElement;
//   final splitZoneControl =
//       web.document.querySelector('#split-zone') as web.HTMLInputElement;
//   final splitAssetTypeControl =
//       web.document.querySelector('#split-asset-type') as web.HTMLInputElement;
//   final splitAssetNameControl =
//       web.document.querySelector('#split-asset-name') as web.HTMLInputElement;
//   final reset = web.document.querySelector('#reset') as web.HTMLButtonElement;
//   final pagination =
//       web.document.querySelector('#pagination') as web.HTMLElement;
//   final previousPage =
//       web.document.querySelector('#previous-page') as web.HTMLButtonElement;
//   final nextPage =
//       web.document.querySelector('#next-page') as web.HTMLButtonElement;
//   final pageLabel = web.document.querySelector('#page-label')!;
//   final tableRows = web.document.querySelector('#ncpc-rows') as web.Element;
//   final chartContainer =
//       web.document.querySelector('#chart-container') as web.HTMLElement;
//   final resultStatus = web.document.querySelector('#result-status')!;
//   final copyCsv =
//       web.document.querySelector('#copy-csv') as web.HTMLButtonElement;
//   final copyStatus = web.document.querySelector('#copy-status')!;
//   final error = web.document.querySelector('#error') as web.HTMLDivElement;
//   final defaultFromMonth = startMonth;
//   final defaultEndMonth = endMonth;
//   var queryNumber = 0;
//   var page = 0;
//   var csv = '';
//   Timer? filterTimer;

//   void addOptions(web.HTMLSelectElement select, Iterable<String> values) {
//     for (final value in values) {
//       final option =
//           web.document.createElement('option') as web.HTMLOptionElement;
//       option.value = value;
//       option.textContent = value;
//       select.append(option);
//     }
//   }

//   Future<void> loadAssetNames() async {
//     final selectedType = assetTypeControl.value;
//     final selectedAsset = assetNameControl.value;
//     final typeFilter = selectedType.isEmpty
//         ? ''
//         : 'WHERE asset_type = ${sqlString(selectedType)}';
//     final data = await query(
//       'SELECT DISTINCT asset_name AS value FROM ncpc_credits '
//       '$typeFilter ORDER BY asset_name',
//     );
//     final values = data
//         .map((row) => row['value']?.toString())
//         .whereType<String>()
//         .toList();

//     while (assetNameControl.options.length > 1) {
//       assetNameControl.remove(assetNameControl.options.length - 1);
//     }
//     addOptions(assetNameControl, values);
//     assetNameControl.value = values.contains(selectedAsset)
//         ? selectedAsset
//         : '';
//   }

//   void showError(Object exception) {
//     error.removeAttribute('hidden');
//     error.textContent = 'Unable to query the NCPC database: $exception';
//     resultStatus.textContent = 'Query failed';
//     print(exception);
//   }

//   Object? displayedValue(Map<String, Object?> record, String column) {
//     final value = record[column];
//     return switch (column) {
//       'month' =>
//         value == null
//             ? ''
//             : '${value.toString().substring(0, 4)}-${value.toString().substring(4)}',
//       'zone_ptid' || 'asset_name' => value?.toString() ?? 'All',
//       'ncpc_credit' => formatCurrency(value),
//       _ => value,
//     };
//   }

//   web.Element cell(Object? value, {String? className}) {
//     final element = web.document.createElement('td');
//     if (className != null) element.className = className;
//     element.textContent = value?.toString() ?? '—';
//     return element;
//   }

//   void renderRows(List<Map<String, Object?>> data) {
//     tableRows.textContent = '';
//     csv = '';
//     copyCsv.disabled = data.isEmpty;

//     if (data.isEmpty) {
//       final row = web.document.createElement('tr');
//       final empty =
//           web.document.createElement('td') as web.HTMLTableCellElement;
//       empty.className = 'has-text-centered py-6 has-text-grey';
//       empty.colSpan = _resultColumns.length;
//       empty.textContent = 'No NCPC credits match these filters.';
//       row.append(empty);
//       tableRows.append(row);
//       return;
//     }

//     for (final record in data) {
//       final row = web.document.createElement('tr');
//       for (final column in _resultColumns) {
//         final className = column == 'ncpc_credit' ? 'has-text-right' : null;
//         row.append(cell(displayedValue(record, column), className: className));
//       }
//       tableRows.append(row);
//     }

//     csv = [
//       _resultHeaders.map(csvValue).join(','),
//       for (final record in data)
//         _resultColumns
//             .map((column) => csvValue(displayedValue(record, column)))
//             .join(','),
//     ].join('\r\n');
//   }

//   void renderChart() {
//     makeTraces(rows);
//     makeLayout();
//     chartContainer.textContent = '';
//     Plotly(
//       container: chartContainer,
//       divId: 'chart',
//       traces: traces,
//       layout: layout,
//     );
//   }

//   String aggregateQuery({
//     required String where,
//     required bool aggregateZone,
//     required bool aggregateAsset,
//   }) {
//     final selections = <String>['month'];
//     final groupBy = <String>['month'];

//     if (aggregateZone) {
//       selections.add('NULL::INTEGER AS zone_ptid');
//     } else {
//       selections.add('zone_ptid');
//       groupBy.add('zone_ptid');
//     }
//     if (aggregateAsset) {
//       selections.add('NULL::VARCHAR AS asset_name');
//     } else {
//       selections.add('asset_name');
//       groupBy.add('asset_name');
//     }
//     if (splitByAssetType) {
//       selections.add('asset_type');
//       groupBy.add('asset_type');
//     }
//     selections.add('SUM(ncpc_credit)::DOUBLE AS ncpc_credit');

//     return '''
// SELECT ${selections.join(',\n  ')}
// FROM ncpc_credits
// WHERE $where
// GROUP BY ${groupBy.join(', ')}
// ''';
//   }

//   Future<void> loadRows() async {
//     final currentQuery = ++queryNumber;
//     error.setAttribute('hidden', '');
//     resultStatus.textContent = 'Querying NCPC credits...';
//     copyStatus.textContent = '';

//     int? selectedFromMonth;
//     int? selectedEndMonth;
//     try {
//       selectedFromMonth = parseMonth(fromMonthControl.value);
//       selectedEndMonth = parseMonth(endMonthControl.value);
//     } on FormatException catch (exception) {
//       resultStatus.textContent = exception.message;
//       return;
//     }
//     if (selectedFromMonth != null) startMonth = selectedFromMonth;
//     if (selectedEndMonth != null) endMonth = selectedEndMonth;
//     fuelType = zonePtidControl.value.isEmpty ? null : zonePtidControl.value;
//     assetName = assetNameControl.value.isEmpty ? null : assetNameControl.value;
//     assetType = assetTypeControl.value.isEmpty ? null : assetTypeControl.value;
//     market = marketControl.value.isEmpty ? null : marketControl.value;
//     splitByZone = splitZoneControl.checked;
//     splitByAssetType = splitAssetTypeControl.checked;
//     splitByAssetName = splitAssetNameControl.checked;

//     final filters = <String>[];
//     if (selectedFromMonth != null) filters.add('month >= $selectedFromMonth');
//     if (selectedEndMonth != null) filters.add('month <= $selectedEndMonth');
//     if (fuelType != null) {
//       filters.add('zone_ptid = ${int.parse(fuelType!)}');
//     }
//     if (assetName != null) {
//       filters.add('asset_name = ${sqlString(assetName!)}');
//     }
//     if (assetType != null) {
//       filters.add('asset_type = ${sqlString(assetType!)}');
//     }
//     if (market != null) {
//       filters.add("market = ${sqlString(market!)}");
//     }
//     final where = filters.isEmpty ? 'TRUE' : filters.join(' AND ');
//     final groupedQuery = aggregateQuery(
//       where: where,
//       aggregateZone: fuelType == null && !splitByZone,
//       aggregateAsset: assetName == null && !splitByAssetName,
//     );
//     final select =
//         '''
// $groupedQuery
// ORDER BY month, zone_ptid NULLS FIRST, asset_name NULLS FIRST
// ''';

//     try {
//       final results = await query(select);
//       if (currentQuery != queryNumber) return;
//       rows = results;
//       final total = rows.length;
//       final data = rows.skip(page * pageSize).take(pageSize).toList();
//       renderRows(data);
//       renderChart();
//       final pageCount = total == 0 ? 1 : (total + pageSize - 1) ~/ pageSize;
//       final first = total == 0 ? 0 : page * pageSize + 1;
//       final last = (page * pageSize + data.length).clamp(0, total);
//       resultStatus.textContent =
//           '$first–$last of $total row${total == 1 ? '' : 's'}';
//       pageLabel.textContent = 'Page ${page + 1} of $pageCount';
//       previousPage.disabled = page == 0;
//       nextPage.disabled = page >= pageCount - 1;
//       pagination.removeAttribute('hidden');
//     } catch (exception) {
//       if (currentQuery == queryNumber) showError(exception);
//     }
//   }

//   void triggerQuery() {
//     filterTimer?.cancel();
//     filterTimer = Timer(const Duration(milliseconds: 300), () {
//       page = 0;
//       loadRows();
//     });
//   }

//   void setControlsEnabled(bool enabled) {
//     for (final control in [
//       fromMonthControl,
//       endMonthControl,
//       zonePtidControl,
//       assetNameControl,
//       assetTypeControl,
//       marketControl,
//       splitZoneControl,
//       splitAssetTypeControl,
//       splitAssetNameControl,
//       reset,
//     ]) {
//       if (enabled) {
//         control.removeAttribute('disabled');
//       } else {
//         control.setAttribute('disabled', '');
//       }
//     }
//   }

//   form.addEventListener(
//     'submit',
//     ((web.Event event) {
//       event.preventDefault();
//       page = 0;
//       loadRows();
//     }).toJS,
//   );
//   reset.addEventListener(
//     'click',
//     ((web.Event event) async {
//       fromMonthControl.value = monthValue(defaultFromMonth);
//       endMonthControl.value = monthValue(defaultEndMonth);
//       zonePtidControl.selectedIndex = 0;
//       assetTypeControl.selectedIndex = 0;
//       await loadAssetNames();
//       marketControl.selectedIndex = 0;
//       splitZoneControl.checked = splitByZone = false;
//       splitAssetTypeControl.checked = splitByAssetType = false;
//       splitAssetNameControl.checked = splitByAssetName = false;
//       page = 0;
//       loadRows();
//     }).toJS,
//   );
//   assetTypeControl.addEventListener(
//     'change',
//     ((web.Event event) async {
//       await loadAssetNames();
//       page = 0;
//       loadRows();
//     }).toJS,
//   );
//   for (final control in [fromMonthControl, endMonthControl]) {
//     control.addEventListener(
//       'input',
//       ((web.Event event) {
//         triggerQuery();
//       }).toJS,
//     );
//   }
//   for (final control in [
//     zonePtidControl,
//     assetNameControl,
//     marketControl,
//     splitZoneControl,
//     splitAssetTypeControl,
//     splitAssetNameControl,
//   ]) {
//     control.addEventListener(
//       'change',
//       ((web.Event event) {
//         page = 0;
//         loadRows();
//       }).toJS,
//     );
//   }
//   previousPage.addEventListener(
//     'click',
//     ((web.Event event) {
//       if (page == 0) return;
//       page--;
//       loadRows();
//     }).toJS,
//   );
//   nextPage.addEventListener(
//     'click',
//     ((web.Event event) {
//       page++;
//       loadRows();
//     }).toJS,
//   );
//   copyCsv.addEventListener(
//     'click',
//     ((web.Event event) async {
//       copyStatus.textContent = '';
//       try {
//         await web.window.navigator.clipboard.writeText(csv).toDart;
//         copyStatus.textContent = 'Copied';
//       } catch (exception) {
//         copyStatus.textContent = 'Copy failed';
//         print(exception);
//       }
//     }).toJS,
//   );

//   try {
//     final options = await Future.wait([
//       query(
//         'SELECT DISTINCT zone_ptid::VARCHAR AS value '
//         'FROM ncpc_credits ORDER BY zone_ptid',
//       ),
//       query(
//         'SELECT DISTINCT asset_type AS value '
//         'FROM ncpc_credits ORDER BY asset_type',
//       ),
//     ]);
//     final values = options
//         .map(
//           (rows) =>
//               rows.map((row) => row['value']?.toString()).whereType<String>(),
//         )
//         .toList();
//     addOptions(zonePtidControl, values[0]);
//     addOptions(assetTypeControl, values[1]);
//     await loadAssetNames();
//     fromMonthControl.value = monthValue(defaultFromMonth);
//     endMonthControl.value = monthValue(defaultEndMonth);
//     setControlsEnabled(true);
//     await loadRows();
//   } catch (exception) {
//     setControlsEnabled(false);
//     showError(exception);
//   }
// }
