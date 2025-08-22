import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../domain/errors/app_failure.dart';
import '../../../domain/models/sales_order/sales_order.dart';
import '../../../domain/models/sales_order_position/sales_order_position.dart';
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

  // ======= Positions API =======
  List<SalesOrderPosition> get positions => editedOrder?.positions ?? const [];

  void addPosition() {
    if (editedOrder == null) return;
    final next = List<SalesOrderPosition>.from(positions)..add(SalesOrderPosition.newEmpty());
    editedOrder = editedOrder!.copyWith(positions: next);
    notifyListeners();
  }

  void removePosition(String id) {
    if (editedOrder == null) return;
    final next = positions.where((p) => p.id != id).toList();
    editedOrder = editedOrder!.copyWith(positions: next);
    notifyListeners();
  }

  void updatePosition({
    required String id,
    String? productName,
    int? quantity,
    double? price,
  }) {
    if (editedOrder == null) return;
    final next = positions
        .map((p) => p.id == id
            ? p.copyWith(
                productName: productName ?? p.productName,
                quantity: quantity ?? p.quantity,
                price: price ?? p.price,
              )
            : p)
        .toList();
    editedOrder = editedOrder!.copyWith(positions: next);
    notifyListeners();
  }

  double get total =>
      positions.fold(0.0, (sum, p) => sum + (p.price * (p.quantity.clamp(0, 1 << 30))));

  // ======= Save =======
  Future<Either<AppFailure, SalesOrder>> save() async {
    if (editedOrder == null) {
      return left(AppFailure.unknown(message: 'Nothing to save'));
    }

    // Basic validation: customer + positions
    if (editedOrder!.customerName.trim().isEmpty) {
      detailError =
          const AppFailure.validation(field: 'customerName', message: 'Customer name is required');
      notifyListeners();
      return left(detailError!);
    }
    for (final p in positions) {
      if (p.productName.trim().isEmpty) {
        detailError = const AppFailure.validation(
          field: 'position.productName',
          message: 'Each position must have a product name',
        );
        notifyListeners();
        return left(detailError!);
      }
      if (p.quantity <= 0) {
        detailError = const AppFailure.validation(
          field: 'position.quantity',
          message: 'Quantity must be greater than 0',
        );
        notifyListeners();
        return left(detailError!);
      }
      if (p.price < 0) {
        detailError = const AppFailure.validation(
          field: 'position.price',
          message: 'Price cannot be negative',
        );
        notifyListeners();
        return left(detailError!);
      }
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
