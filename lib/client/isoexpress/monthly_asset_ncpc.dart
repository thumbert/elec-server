import 'dart:convert';

import 'package:http/http.dart' as http;

/// Function to query records from the DuckDB table via REST API
/// Use the [QueryFilter] to specify filtering criteria.  Note:
/// an empty filter will return all records if [limit] is not specified.
/// [rootUrl] is the base URL of the API endpoint.
/// Optional [limit] can be provided to limit the number of records.
///
Future<List<Record>> queryRecords({
  required QueryFilter filter,
  required String rootUrl,
  String? accessToken,
  int? limit,
  http.Client? client,
}) async {
  client ??= http.Client();
  final queryParams = filter.toUriParams();
  if (limit != null) {
    queryParams['_limit'] = limit.toString();
  }
  final uri = Uri.parse(rootUrl)
      .replace(path: '/isone/monthly_asset_ncpc', queryParameters: queryParams);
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
    required this.month,
    required this.zonePtid,
    required this.assetId,
    required this.assetName,
    required this.assetType,
    required this.daNcpcCredit,
    required this.rtNcpcCredit,
  });

  final int month;
  final int zonePtid;
  final int assetId;
  final String assetName;
  final AssetType assetType;
  final num daNcpcCredit;
  final num rtNcpcCredit;

  static Record fromJson(Map<String, dynamic> json) {
    return Record(
      month: json['month'] as int,
      zonePtid: json['zone_ptid'] as int,
      assetId: json['asset_id'] as int,
      assetName: json['asset_name'] as String,
      assetType: AssetType.parse(json['asset_type'] as String),
      daNcpcCredit: json['da_ncpc_credit'] as num,
      rtNcpcCredit: json['rt_ncpc_credit'] as num,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'month': month,
      'zone_ptid': zonePtid,
      'asset_id': assetId,
      'asset_name': assetName,
      'asset_type': assetType.toString(),
      'da_ncpc_credit': daNcpcCredit,
      'rt_ncpc_credit': rtNcpcCredit,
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
        other.month == month &&
        other.zonePtid == zonePtid &&
        other.assetId == assetId &&
        other.assetName == assetName &&
        other.assetType == assetType &&
        other.daNcpcCredit == daNcpcCredit &&
        other.rtNcpcCredit == rtNcpcCredit &&
        true;
  }

  @override
  int get hashCode {
    return Object.hashAll([
      month,
      zonePtid,
      assetId,
      assetName,
      assetType,
      daNcpcCredit,
      rtNcpcCredit,
    ]);
  }
}

enum AssetType {
  assetRELATEDDEMAND,
  demandRESPONSERESOURCE,
  generator;

  static AssetType parse(String value) {
    return switch (value.toLowerCase()) {
      'asset related demand' => AssetType.assetRELATEDDEMAND,
      'demand response resource' => AssetType.demandRESPONSERESOURCE,
      'generator' => AssetType.generator,
      _ => throw ArgumentError("Invalid value for AssetType: $value"),
    };
  }

  @override
  String toString() {
    return switch (this) {
      AssetType.assetRELATEDDEMAND => 'ASSET RELATED DEMAND',
      AssetType.demandRESPONSERESOURCE => 'DEMAND RESPONSE RESOURCE',
      AssetType.generator => 'GENERATOR',
    };
  }
}

class QueryFilter {
  QueryFilter({
    this.month,
    this.monthIn,
    this.monthGte,
    this.monthLte,
    this.assetId,
    this.assetIdIn,
    this.assetIdGte,
    this.assetIdLte,
  });

  int? month;
  List<int>? monthIn;
  int? monthGte;
  int? monthLte;
  int? assetId;
  List<int>? assetIdIn;
  int? assetIdGte;
  int? assetIdLte;

  Map<String, String> toUriParams() {
    final params = <String, String>{};
    if (month != null) {
      params['month'] = month.toString();
    }
    if (monthIn != null) {
      params['month_in'] = monthIn!.map((e) => e.toString()).join(',');
    }
    if (monthGte != null) {
      params['month_gte'] = monthGte.toString();
    }
    if (monthLte != null) {
      params['month_lte'] = monthLte.toString();
    }
    if (assetId != null) {
      params['asset_id'] = assetId.toString();
    }
    if (assetIdIn != null) {
      params['asset_id_in'] = assetIdIn!.map((e) => e.toString()).join(',');
    }
    if (assetIdGte != null) {
      params['asset_id_gte'] = assetIdGte.toString();
    }
    if (assetIdLte != null) {
      params['asset_id_lte'] = assetIdLte.toString();
    }
    return params;
  }

  @override
  String toString() {
    var buffer = StringBuffer();
    buffer.writeln('QueryFilter:');
    buffer.writeln('  month: $month');
    buffer.writeln('  monthIn: $monthIn');
    buffer.writeln('  monthGte: $monthGte');
    buffer.writeln('  monthLte: $monthLte');
    buffer.writeln('  assetId: $assetId');
    buffer.writeln('  assetIdIn: $assetIdIn');
    buffer.writeln('  assetIdGte: $assetIdGte');
    buffer.writeln('  assetIdLte: $assetIdLte');
    return buffer.toString();
  }
}
