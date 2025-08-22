import 'dart:async';

import 'package:fpdart/fpdart.dart';


import '../../../domain/errors/app_failure.dart';
import '../../../domain/models/sales_order/sales_order.dart';
import 'sales_order_repository.dart';

class SalesOrderRepositoryLocal implements SalesOrderRepository {
  final List<SalesOrder> _cache = [
    SalesOrder(id: 'SO-1001', createdAt: DateTime.now().subtract(const Duration(days: 3)), customerName: 'Acme Corp.'),
    SalesOrder(id: 'SO-1002', createdAt: DateTime.now().subtract(const Duration(days: 2)), customerName: 'Globex'),
    SalesOrder(id: 'SO-1003', createdAt: DateTime.now().subtract(const Duration(days: 1)), customerName: 'Soylent'),
  ];

  @override
  Future<Either<AppFailure, List<SalesOrder>>> getCachedOrders() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    // Clone to protect internal state
    final list = List<SalesOrder>.from(_cache)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return right(list);
  }

  @override
  Future<Either<AppFailure, SalesOrder>> upsert(SalesOrder order) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    try {
      final idx = _cache.indexWhere((o) => o.id == order.id);
      if (idx >= 0) {
        _cache[idx] = order;
      } else {
        _cache.add(order);
      }
      return right(order);
    } catch (e) {
      return left(AppFailure.storage(message: 'Failed to save: $e'));
    }
  }

  @override
  Future<Either<AppFailure, Unit>> delete(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final idx = _cache.indexWhere((o) => o.id == id);
    if (idx == -1) return left(AppFailure.notFound(id: id));
    _cache.removeAt(idx);
    return right(unit);
  }
}
