import 'package:fpdart/fpdart.dart';

import '../../../data/repositories/sales_order/sales_order_repository.dart';
import '../../errors/app_failure.dart';
import '../../models/sales_order/sales_order.dart';

class UpsertOrderUseCase {
  final SalesOrderRepository _repo;
  UpsertOrderUseCase(this._repo);

  Future<Either<AppFailure, SalesOrder>> call(SalesOrder order) {
    if (order.customerName.trim().isEmpty) {
      return Future.value(
        left(AppFailure.validation(field: 'customerName', message: 'Customer name is required')),
      );
    }
    return _repo.upsert(order);
  }
}