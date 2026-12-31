import 'package:intl/intl.dart';

final _money = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

String formatMoney(num? value, {String fallback = 'Consultar'}) {
  if (value == null || value <= 0) return fallback;
  return _money.format(value);
}

String locationLine({
  String? neighborhood,
  String? city,
  String? location,
  String? uf,
}) {
  if (location != null && location.trim().isNotEmpty) return location.trim();
  return [neighborhood, city, uf]
      .where((part) => part != null && part.trim().isNotEmpty)
      .map((part) => part!.trim())
      .join(', ');
}

String resolveMediaUrl(String? raw, String baseUrl) {
  if (raw == null) return '';
  final value = raw.trim();
  if (value.isEmpty) return '';
  if (value.startsWith('http://') ||
      value.startsWith('https://') ||
      value.startsWith('data:')) {
    return value;
  }
  if (value.startsWith('/')) {
    return '$baseUrl$value';
  }
  return '$baseUrl/$value';
}

int? asInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

double? asDouble(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString().replaceAll(',', '.'));
}

String asString(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  final text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

List<String> asStringList(dynamic value) {
  if (value is! List) return const [];
  return value
      .map((item) => item?.toString().trim() ?? '')
      .where((item) => item.isNotEmpty)
      .toList();
}
