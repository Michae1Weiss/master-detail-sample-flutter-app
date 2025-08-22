// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sales_order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SalesOrder _$SalesOrderFromJson(Map<String, dynamic> json) => _SalesOrder(
  id: json['id'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  customerName: json['customerName'] as String,
  positions:
      (json['positions'] as List<dynamic>?)
          ?.map((e) => SalesOrderPosition.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <SalesOrderPosition>[],
);

Map<String, dynamic> _$SalesOrderToJson(_SalesOrder instance) =>
    <String, dynamic>{
      'id': instance.id,
      'createdAt': instance.createdAt.toIso8601String(),
      'customerName': instance.customerName,
      'positions': instance.positions,
    };
