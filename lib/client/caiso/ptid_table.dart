import 'dart:convert';

import 'package:http/http.dart' as http;

/// Function to query records from the DuckDB table via REST API
/// Use the [QueryFilter] to specify filtering criteria.  Note:
/// an empty filter will return all records if [limit] is not specified.
/// [rootUrl] is the base URL of the API endpoint.
/// Optional [limit] can be provided to limit the number of records.
///
Future<List<Record>> queryRecords({
  required String rootUrl,
  String? accessToken,
  int? limit,
  http.Client? client,
}) async {
  client ??= http.Client();
  final queryParams = <String, String>{};
  if (limit != null) {
    queryParams['_limit'] = limit.toString();
  }
  final uri = Uri.parse(rootUrl)
      .replace(path: '/caiso/node_table/all', queryParameters: queryParams);
  final headers = <String, String>{
    if (accessToken != null) 'Authorization': 'Bearer $accessToken',
  };
  final response = await client.get(uri, headers: headers);
  if (response.statusCode != 200) {
    throw Exception('Failed to load records: ${response.statusCode}');
  }
  final List<dynamic> jsonList = jsonDecode(response.body);
  return jsonList.map((json) => Record.fromJson(json)).toList();
}

class Record {
  Record({required this.name});

  final String name;

  static Record fromJson(Map<String, dynamic> json) {
    return Record(name: json['name'] as String);
  }

  Map<String, dynamic> toJson() {
    return {'name': name};
  }

  @override
  String toString() {
    return toJson().toString();
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Record && other.name == name;
  }

  @override
  int get hashCode {
    return Object.hashAll([name]);
  }
}
