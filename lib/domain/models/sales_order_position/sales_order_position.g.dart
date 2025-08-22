// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sales_order_position.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SalesOrderPosition _$SalesOrderPositionFromJson(Map<String, dynamic> json) =>
    _SalesOrderPosition(
      id: json['id'] as String,
      productName: json['productName'] as String,
      quantity: (json['quantity'] as num).toInt(),
      price: (json['price'] as num).toDouble(),
    );

Map<String, dynamic> _$SalesOrderPositionToJson(_SalesOrderPosition instance) =>
    <String, dynamic>{
      'id': instance.id,
      'productName': instance.productName,
      'quantity': instance.quantity,
      'price': instance.price,
    };
