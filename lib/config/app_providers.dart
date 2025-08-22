import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../data/repositories/sales_order/sales_order_repository.dart';
import '../data/repositories/sales_order/sales_order_repository_local.dart';
import '../domain/use_cases/sales_order/get_orders_use_case.dart';
import '../domain/use_cases/sales_order/upsert_order_use_case.dart';


class AppProviders {
  static List<SingleChildWidget> build() {
    return [
      // Data layer singletons
      Provider<SalesOrderRepository>(
        create: (_) => SalesOrderRepositoryLocal(),
      ),

      // Domain layer use-cases
      Provider<GetOrdersUseCase>(
        create: (ctx) => GetOrdersUseCase(ctx.read<SalesOrderRepository>()),
      ),
      Provider<UpsertOrderUseCase>(
        create: (ctx) => UpsertOrderUseCase(ctx.read<SalesOrderRepository>()),
      ),
    ];
  }
}
