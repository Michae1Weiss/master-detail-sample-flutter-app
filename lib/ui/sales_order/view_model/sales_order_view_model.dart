import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../domain/errors/app_failure.dart';
import '../../../domain/models/sales_order/sales_order.dart';
import '../../../domain/use_cases/sales_order/get_orders_use_case.dart';
import '../../../domain/use_cases/sales_order/upsert_order_use_case.dart';


class SalesOrderViewModel extends ChangeNotifier {
  final GetOrdersUseCase _getOrdersUseCase;
  final UpsertOrderUseCase _upsertOrderUseCase;

  SalesOrderViewModel({
    required GetOrdersUseCase getOrdersUseCase,
    required UpsertOrderUseCase upsertOrderUseCase,
  })  : _getOrdersUseCase = getOrdersUseCase,
        _upsertOrderUseCase = upsertOrderUseCase;

  // Master list state
  bool listLoading = false;
  AppFailure? listError;
  List<SalesOrder> orders = const [];

  // Detail state
  bool saving = false;
  AppFailure? detailError;
  SalesOrder? selectedOrder; // last saved value for the detail
  SalesOrder? editedOrder; // current edits

  // ======= Load =======
  Future<void> loadOrders() async {
    listLoading = true;
    listError = null;
    notifyListeners();

    final res = await _getOrdersUseCase();
    res.match(
      (l) => listError = l,
      (r) => orders = r,
    );
    listLoading = false;
    notifyListeners();
  }

  // ======= Selection / Editing =======
  void selectOrder(SalesOrder order) {
    selectedOrder = order;
    editedOrder = order;
    detailError = null;
    notifyListeners();
  }

  void createNewDraft() {
    final draft = SalesOrder.newDraft();
    selectedOrder = draft;
    editedOrder = draft;
    detailError = null;
    notifyListeners();
  }

  void updateCustomerName(String name) {
    if (editedOrder == null) return;
    editedOrder = editedOrder!.copyWith(customerName: name);
    notifyListeners();
  }

  bool get hasUnsavedChanges {
    if (selectedOrder == null || editedOrder == null) return false;
    return selectedOrder != editedOrder;
  }

  void discardChanges() {
    editedOrder = selectedOrder;
    detailError = null;
    notifyListeners();
  }

  // ======= Save =======
  Future<Either<AppFailure, SalesOrder>> save() async {
    if (editedOrder == null) {
      return left(AppFailure.unknown(message: 'Nothing to save'));
    }
    saving = true;
    detailError = null;
    notifyListeners();

    final result = await _upsertOrderUseCase(editedOrder!);

    result.match(
      (l) => detailError = l,
      (saved) {
        selectedOrder = saved;
        editedOrder = saved;
        // Upsert into the list
        final idx = orders.indexWhere((o) => o.id == saved.id);
        if (idx >= 0) {
          orders = List<SalesOrder>.from(orders)..[idx] = saved;
        } else {
          orders = List<SalesOrder>.from(orders)..insert(0, saved);
        }
      },
    );

    saving = false;
    notifyListeners();
    return result;
  }
}
