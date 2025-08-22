import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'domain/use_cases/sales_order/get_orders_use_case.dart';
import 'domain/use_cases/sales_order/upsert_order_use_case.dart';
import 'ui/home/home_screen.dart';
import 'ui/sales_order/view_model/sales_order_view_model.dart';
import 'ui/sales_order/widgets/sales_order_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/sales-order',
        builder: (context, state) {
          final getOrders = context.read<GetOrdersUseCase>();
          final upsertOrder = context.read<UpsertOrderUseCase>();
          return ChangeNotifierProvider<SalesOrderViewModel>(
            create: (_) => SalesOrderViewModel(
              getOrdersUseCase: getOrders,
              upsertOrderUseCase: upsertOrder,
            )..loadOrders(),
            child: const SalesOrderScreen(),
          );
        },
      ),
    ],
  );
}
