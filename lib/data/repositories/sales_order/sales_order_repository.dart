import 'package:fpdart/fpdart.dart';

import '../../../domain/errors/app_failure.dart';
import '../../../domain/models/sales_order/sales_order.dart';



abstract class SalesOrderRepository {
  Future<Either<AppFailure, List<SalesOrder>>> getCachedOrders();
  Future<Either<AppFailure, SalesOrder>> upsert(SalesOrder order);
  Future<Either<AppFailure, Unit>> delete(String id);
}