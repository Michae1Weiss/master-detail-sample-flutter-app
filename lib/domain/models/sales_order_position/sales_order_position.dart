import 'package:freezed_annotation/freezed_annotation.dart';

part 'sales_order_position.freezed.dart';
part 'sales_order_position.g.dart';

@freezed
abstract class SalesOrderPosition with _$SalesOrderPosition {
  const factory SalesOrderPosition({
    required String id,
    required String productName,
    required int quantity,
    required double price,
  }) = _SalesOrderPosition;

  factory SalesOrderPosition.newEmpty() => SalesOrderPosition(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        productName: '',
        quantity: 1,
        price: 0.0,
      );

  factory SalesOrderPosition.fromJson(Map<String, dynamic> json) =>
      _$SalesOrderPositionFromJson(json);
}