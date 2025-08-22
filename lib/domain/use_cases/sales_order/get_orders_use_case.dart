import 'package:fpdart/fpdart.dart';


import '../../../data/repositories/sales_order/sales_order_repository.dart';
import '../../errors/app_failure.dart';
import '../../models/sales_order/sales_order.dart';

class GetOrdersUseCase {
  final SalesOrderRepository _repo;
  GetOrdersUseCase(this._repo);

  Future<Either<AppFailure, List<SalesOrder>>> call() {
    return _repo.getCachedOrders();
  }
}
