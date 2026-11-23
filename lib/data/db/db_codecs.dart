/// Lossless timestamp & collection codecs shared across Drift repositories.
int encodeDateTime(DateTime value) => value.microsecondsSinceEpoch;

DateTime decodeDateTime(int micros) =>
    DateTime.fromMicrosecondsSinceEpoch(micros);

int? encodeNullableDateTime(DateTime? value) => value?.microsecondsSinceEpoch;

DateTime? decodeNullableDateTime(int? micros) =>
    micros == null ? null : DateTime.fromMicrosecondsSinceEpoch(micros);

String encodeIntCollection(Iterable<int> values) {
  final sorted = values.toSet().toList()..sort();
  return sorted.join(',');
}

List<int> decodeIntList(String raw) {
  if (raw.trim().isEmpty) return const [];
  return raw
      .split(',')
      .where((part) => part.isNotEmpty)
      .map(int.parse)
      .toList();
}

Set<int> decodeIntSet(String raw) => decodeIntList(raw).toSet();
