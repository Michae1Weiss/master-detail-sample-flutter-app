import 'package:freezed_annotation/freezed_annotation.dart';

part 'sales_order.freezed.dart';
part 'sales_order.g.dart';

@freezed
abstract class SalesOrder with _$SalesOrder {
  const factory SalesOrder({
    required String id,
    required DateTime createdAt,
    required String customerName,
        @Default(<SalesOrderPosition>[]) List<SalesOrderPosition> positions,
  }) = _SalesOrder;

  factory SalesOrder.newDraft({
    String? customerName,
    DateTime? createdAt,
  }) =>
      SalesOrder(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        createdAt: createdAt ?? DateTime.now(),
        customerName: customerName ?? '',
      );

  factory SalesOrder.fromJson(Map<String, dynamic> json) =>
      _$SalesOrderFromJson(json);
}