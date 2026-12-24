// Auto-generated Dart stub for DuckDB table: outages
// Created on 2026-12-20 with Dart package reduct

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:date/date.dart';
import 'package:timezone/timezone.dart';

/// Function to query records from the DuckDB table via REST API
/// Use the [QueryFilter] to specify filtering criteria.  Note:
/// an empty filter will return all records if [limit] is not specified.
/// [rootUrl] is the base URL of the API endpoint.
/// Optional [limit] can be provided to limit the number of records.
///
Future<List<Record>> queryRecords({
  required QueryFilter filter,
  required String rootUrl,
  int? limit,
  String? accessToken,
  http.Client? client,
}) async {
  client ??= http.Client();
  final queryParams = filter.toUriParams();
  if (limit != null) {
    queryParams['_limit'] = limit.toString();
  }
  final uri = Uri.parse(rootUrl).replace(
    path: '/isone/transmission/outages/short_term',
    queryParameters: queryParams,
  );
  final headers = <String, String>{};
  if (accessToken != null) {
    headers['Authorization'] = 'Bearer $accessToken';
  }
  final response = await client.get(uri, headers: headers);
  if (response.statusCode != 200) {
    throw Exception('Failed to load records: ${response.statusCode}');
  }
  final List<dynamic> jsonList = jsonDecode(response.body);
  return jsonList.map((json) => Record.fromJson(json)).toList();
}

class Record {
  Record({
    required this.asOf,
    required this.applicationNumber,
    required this.company1,
    required this.company2,
    required this.station,
    required this.equipmentType,
    required this.equipmentDescription,
    required this.voltage,
    required this.plannedStart,
    required this.plannedEnd,
    required this.actualStart,
    required this.actualEnd,
    required this.status,
    required this.requestType,
    required this.isEconomic,
    required this.isOverrun,
  });

  final Date asOf;
  final int applicationNumber;
  final String company1;
  final String? company2;
  final String? station;
  final EquipmentType equipmentType;
  final String? equipmentDescription;
  final int voltage;
  final TZDateTime plannedStart;
  final TZDateTime plannedEnd;
  final TZDateTime? actualStart;
  final TZDateTime? actualEnd;
  final Status status;
  final String requestType;
  final bool? isEconomic;
  final bool? isOverrun;

  static Record fromJson(Map<String, dynamic> json) {
    return Record(
      asOf: Date.parse(json['as_of'] as String),
      applicationNumber: json['application_number'] as int,
      company1: json['company1'] as String,
      company2: json['company2'] as String?,
      station: json['station'] as String?,
      equipmentType: EquipmentType.parse(json['equipment_type'] as String),
      equipmentDescription: json['equipment_description'] as String?,
      voltage: json['voltage'] as int,
      plannedStart: TZDateTime.parse(
        getLocation('America/New_York'),
        json['planned_start'] as String,
      ),
      plannedEnd: TZDateTime.parse(
        getLocation('America/New_York'),
        json['planned_end'] as String,
      ),
      actualStart: json['actual_start'] == null
          ? null
          : TZDateTime.parse(
              getLocation('America/New_York'),
              json['actual_start'] as String,
            ),
      actualEnd: json['actual_end'] == null
          ? null
          : TZDateTime.parse(
              getLocation('America/New_York'),
              json['actual_end'] as String,
            ),
      status: Status.parse(json['status'] as String),
      requestType: json['request_type'] as String,
      isEconomic: json['is_economic'] as bool?,
      isOverrun: json['is_overrun'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'as_of': asOf.toIso8601String(),
      'application_number': applicationNumber,
      'company1': company1,
      'company2': company2,
      'station': station,
      'equipment_type': equipmentType.toString(),
      'equipment_description': equipmentDescription,
      'voltage': voltage,
      'planned_start': plannedStart.toIso8601String(),
      'planned_end': plannedEnd.toIso8601String(),
      'actual_start': actualStart?.toIso8601String(),
      'actual_end': actualEnd?.toIso8601String(),
      'status': status.toString(),
      'request_type': requestType,
      'is_economic': isEconomic,
      'is_overrun': isOverrun,
    };
  }

  @override
  String toString() {
    return toJson().toString();
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Record &&
        other.asOf == asOf &&
        other.applicationNumber == applicationNumber &&
        other.company1 == company1 &&
        other.company2 == company2 &&
        other.station == station &&
        other.equipmentType == equipmentType &&
        other.equipmentDescription == equipmentDescription &&
        other.voltage == voltage &&
        other.plannedStart == plannedStart &&
        other.plannedEnd == plannedEnd &&
        other.actualStart == actualStart &&
        other.actualEnd == actualEnd &&
        other.status == status &&
        other.requestType == requestType &&
        other.isEconomic == isEconomic &&
        other.isOverrun == isOverrun &&
        true;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      asOf,
      applicationNumber,
      company1,
      company2,
      station,
      equipmentType,
      equipmentDescription,
      voltage,
      plannedStart,
      plannedEnd,
      actualStart,
      actualEnd,
      status,
      requestType,
      isEconomic,
      isOverrun,
    ]);
  }
}

enum EquipmentType {
  breaker,
  line,
  powertransformer;

  static EquipmentType parse(String value) {
    return switch (value.toLowerCase()) {
      'breaker' => EquipmentType.breaker,
      'line' => EquipmentType.line,
      'powertransformer' => EquipmentType.powertransformer,
      _ => throw ArgumentError("Invalid value for EquipmentType: $value"),
    };
  }

  @override
  String toString() {
    return switch (this) {
      EquipmentType.breaker => 'Breaker',
      EquipmentType.line => 'Line',
      EquipmentType.powertransformer => 'PowerTransformer',
    };
  }
}

enum Status {
  approved,
  implemented,
  interimApproved,
  negotiate,
  study,
  submitted;

  static Status parse(String value) {
    return switch (value.toLowerCase()) {
      'approved' => Status.approved,
      'implemented' => Status.implemented,
      'interim approved' => Status.interimApproved,
      'negotiate' => Status.negotiate,
      'study' => Status.study,
      'submitted' => Status.submitted,
      _ => throw ArgumentError("Invalid value for Status: $value"),
    };
  }

  @override
  String toString() {
    return switch (this) {
      Status.approved => 'Approved',
      Status.implemented => 'Implemented',
      Status.interimApproved => 'Interim Approved',
      Status.negotiate => 'Negotiate',
      Status.study => 'Study',
      Status.submitted => 'Submitted',
    };
  }
}

class QueryFilter {
  QueryFilter({
    this.station,
    this.stationLike,
    this.stationIn,
    this.equipmentType,
    this.equipmentTypeIn,
    this.equipmentDescription,
    this.equipmentDescriptionLike,
    this.equipmentDescriptionIn,
    this.plannedStart,
    this.plannedStartGte,
    this.plannedStartLt,
    this.plannedEnd,
    this.plannedEndGte,
    this.plannedEndLt,
  });

  String? station;
  String? stationLike;
  List<String>? stationIn;
  EquipmentType? equipmentType;
  List<EquipmentType>? equipmentTypeIn;
  String? equipmentDescription;
  String? equipmentDescriptionLike;
  List<String>? equipmentDescriptionIn;
  TZDateTime? plannedStart;
  TZDateTime? plannedStartGte;
  TZDateTime? plannedStartLt;
  TZDateTime? plannedEnd;
  TZDateTime? plannedEndGte;
  TZDateTime? plannedEndLt;

  Map<String, String> toUriParams() {
    final params = <String, String>{};
    if (station != null) {
      params['station'] = station.toString();
    }
    if (stationLike != null) {
      params['station_like'] = stationLike.toString();
    }
    if (stationIn != null) {
      params['station_in'] = stationIn!.map((e) => e.toString()).join(',');
    }
    if (equipmentType != null) {
      params['equipment_type'] = equipmentType.toString();
    }
    if (equipmentTypeIn != null) {
      params['equipment_type_in'] = equipmentTypeIn!
          .map((e) => e.toString())
          .join(',');
    }
    if (equipmentDescription != null) {
      params['equipment_description'] = equipmentDescription.toString();
    }
    if (equipmentDescriptionLike != null) {
      params['equipment_description_like'] = equipmentDescriptionLike
          .toString();
    }
    if (equipmentDescriptionIn != null) {
      params['equipment_description_in'] = equipmentDescriptionIn!
          .map((e) => e.toString())
          .join(',');
    }
    if (plannedStart != null) {
      params['planned_start'] =
          '${plannedStart!.toIso8601String()}[${plannedStart!.location.name}]';
    }
    if (plannedStartGte != null) {
      params['planned_start_gte'] =
          '${plannedStartGte!.toIso8601String()}[${plannedStartGte!.location.name}]';
    }
    if (plannedStartLt != null) {
      params['planned_start_lt'] =
          '${plannedStartLt!.toIso8601String()}[${plannedStartLt!.location.name}]';
    }
    if (plannedEnd != null) {
      params['planned_end'] =
          '${plannedEnd!.toIso8601String()}[${plannedEnd!.location.name}]';
    }
    if (plannedEndGte != null) {
      params['planned_end_gte'] =
          '${plannedEndGte!.toIso8601String()}[${plannedEndGte!.location.name}]';
    }
    if (plannedEndLt != null) {
      params['planned_end_lt'] =
          '${plannedEndLt!.toIso8601String()}[${plannedEndLt!.location.name}]';
    }
    return params;
  }

  @override
  String toString() {
    var buffer = StringBuffer();
    buffer.writeln('QueryFilter:');
    buffer.writeln('  station: $station');
    buffer.writeln('  stationLike: $stationLike');
    buffer.writeln('  stationIn: $stationIn');
    buffer.writeln('  equipmentType: $equipmentType');
    buffer.writeln('  equipmentTypeIn: $equipmentTypeIn');
    buffer.writeln('  equipmentDescription: $equipmentDescription');
    buffer.writeln('  equipmentDescriptionLike: $equipmentDescriptionLike');
    buffer.writeln('  equipmentDescriptionIn: $equipmentDescriptionIn');
    buffer.writeln('  plannedStart: $plannedStart');
    buffer.writeln('  plannedStartGte: $plannedStartGte');
    buffer.writeln('  plannedStartLt: $plannedStartLt');
    buffer.writeln('  plannedEnd: $plannedEnd');
    buffer.writeln('  plannedEndGte: $plannedEndGte');
    buffer.writeln('  plannedEndLt: $plannedEndLt');
    return buffer.toString();
  }
}
