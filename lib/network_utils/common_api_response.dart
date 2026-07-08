/// Generic wrapper around the backend's `{ "data": [...] }` response shape.
///
/// [data] holds the parsed list of entities, while [raw] keeps the full decoded
/// response so view-models can still inspect flags such as `message`/`status`.
class CommonApiResponse<T> {
  final List<T> data;
  final Map<String, dynamic> raw;

  CommonApiResponse({required this.data, required this.raw});

  /// First parsed item, or null when the response carried no data.
  T? get firstOrNull => data.isEmpty ? null : data.first;

  bool get isEmpty => data.isEmpty;
  bool get isNotEmpty => data.isNotEmpty;

  /// Whether the backend envelope reported success (code == 1).
  bool get isSuccess => raw['code'] == 1;

  /// Parsed items on success; an empty list on an error envelope, so error
  /// rows such as `{errmsg: ...}` are never surfaced as real entities.
  List<T> get successData => isSuccess ? data : <T>[];

  factory CommonApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final dynamic payload = json['data'];
    final List<Map<String, dynamic>> items;
    if (payload is List) {
      items = payload
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } else if (payload is Map) {
      items = [Map<String, dynamic>.from(payload)];
    } else {
      items = [];
    }
    return CommonApiResponse<T>(
      data: items.map(fromJson).toList(),
      raw: json,
    );
  }
}
