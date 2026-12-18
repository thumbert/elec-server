// Auto-generated Dart stub for DuckDB table: ptid_table
// Created on 2026-12-06 with Dart package reduct

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:date/date.dart';

/// Function to query records from the DuckDB table via REST API
/// Use the [QueryFilter] to specify filtering criteria.  Note:
/// an empty filter will return all records if [limit] is not specified.
/// [rootUrl] is the base URL of the API endpoint.
/// Optional [limit] can be provided to limit the number of records.
///
Future<List<Record>> queryRecords({ required QueryFilter filter,  required String rootUrl, String? accessToken, int? limit,  http.Client? client, }) async {
  client ??= http.Client();
  final queryParams = filter.toUriParams();
  if (limit != null) {
    queryParams['_limit'] = limit.toString();
  }
  final uri = Uri.parse(rootUrl).replace(
    path: '/pjm/ptid_table',
    queryParameters: queryParams,
  );
  final response = await client.get(uri, headers: {
    if (accessToken != null) 'Authorization': 'Bearer $accessToken',
  });
  if (response.statusCode != 200) {
    throw Exception('Failed to load records: ${response.statusCode}');
  }
  final List<dynamic> jsonList = jsonDecode(response.body);
  return jsonList.map((json) => Record.fromJson(json)).toList();
}

class Record {
  Record({required this.ptid, required this.name, required this.nodeType, required this.nodeSubtype, required this.zone, required this.voltageLevel, required this.effectiveDate, required this.terminationDate, });

  final int ptid;
  final String name;
  final NodeType nodeType;
  final NodeSubtype? nodeSubtype;
  final String? zone;
  final String? voltageLevel;
  final Date effectiveDate;
  final Date? terminationDate;

  static Record fromJson(Map<String, dynamic> json) {
    return Record(
      ptid: json['ptid'] as int,
      name: json['name'] as String,
      nodeType: NodeType.parse(json['node_type'] as String),
      nodeSubtype: json['node_subtype'] == null ? null : NodeSubtype.parse(json['node_subtype'] as String),
      zone: json['zone'] as String?,
      voltageLevel: json['voltage_level'] as String?,
      effectiveDate: Date.parse(json['effective_date'] as String),
      terminationDate: json['termination_date'] == null ? null : Date.parse(json['termination_date'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ptid': ptid,
      'name': name,
      'node_type': nodeType.toString(),
      'node_subtype': nodeSubtype?.toString(),
      'zone': zone,
      'voltage_level': voltageLevel,
      'effective_date': effectiveDate.toIso8601String(),
      'termination_date': terminationDate?.toIso8601String(),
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
        other.ptid == ptid &&
        other.name == name &&
        other.nodeType == nodeType &&
        other.nodeSubtype == nodeSubtype &&
        other.zone == zone &&
        other.voltageLevel == voltageLevel &&
        other.effectiveDate == effectiveDate &&
        other.terminationDate == terminationDate &&
        true;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      ptid,
      name,
      nodeType,
      nodeSubtype,
      zone,
      voltageLevel,
      effectiveDate,
      terminationDate,
    ]);
  }
}

enum NodeType {
    aggregate,
    bus;

  static NodeType parse(String value) {
    return switch (value.toLowerCase()) {
      'aggregate' => NodeType.aggregate,
      'bus' => NodeType.bus,
      _ => throw ArgumentError("Invalid value for NodeType: $value"),
    };
  }

  @override
  String toString() {
    return switch (this) {
      NodeType.aggregate => 'aggregate',
      NodeType.bus => 'bus',
    };
  }
}

enum NodeSubtype {
    aggregate,
    ehv,
    ext,
    gen,
    hub,
    interface,
    load,
    residualMeteredEdc,
    zone;

  static NodeSubtype parse(String value) {
    return switch (value.toLowerCase()) {
      'aggregate' => NodeSubtype.aggregate,
      'ehv' => NodeSubtype.ehv,
      'ext' => NodeSubtype.ext,
      'gen' => NodeSubtype.gen,
      'hub' => NodeSubtype.hub,
      'interface' => NodeSubtype.interface,
      'load' => NodeSubtype.load,
      'residual_metered_edc' => NodeSubtype.residualMeteredEdc,
      'zone' => NodeSubtype.zone,
      _ => throw ArgumentError("Invalid value for NodeSubtype: $value"),
    };
  }

  @override
  String toString() {
    return switch (this) {
      NodeSubtype.aggregate => 'aggregate',
      NodeSubtype.ehv => 'ehv',
      NodeSubtype.ext => 'ext',
      NodeSubtype.gen => 'gen',
      NodeSubtype.hub => 'hub',
      NodeSubtype.interface => 'interface',
      NodeSubtype.load => 'load',
      NodeSubtype.residualMeteredEdc => 'residual_metered_edc',
      NodeSubtype.zone => 'zone',
    };
  }
}

class QueryFilter {
  QueryFilter({this.nodeSubtype, this.nodeSubtypeIn, });

  NodeSubtype? nodeSubtype;
  List<NodeSubtype>? nodeSubtypeIn;

  Map<String, String> toUriParams() {
    final params = <String, String>{};
    if (nodeSubtype != null) { params['node_subtype'] = nodeSubtype.toString();}
    if (nodeSubtypeIn != null) { params['node_subtype_in'] = nodeSubtypeIn!.map((e) => e.toString()).join(',');}
    return params;
  }

  @override
  String toString() {
    var buffer = StringBuffer();
    buffer.writeln('QueryFilter:');
    buffer.writeln('  nodeSubtype: $nodeSubtype');
    buffer.writeln('  nodeSubtypeIn: $nodeSubtypeIn');
    return buffer.toString();
  }
}
