import 'package:json_annotation/json_annotation.dart';

/// Dates du journal et des projections : toujours écrites et relues en UTC
/// (ISO 8601, suffixe `Z`), quel que soit le fuseau de l'appareil.
class UtcDateTimeConverter implements JsonConverter<DateTime, String> {
  const UtcDateTimeConverter();

  @override
  DateTime fromJson(String json) => DateTime.parse(json).toUtc();

  @override
  String toJson(DateTime object) => object.toUtc().toIso8601String();
}
