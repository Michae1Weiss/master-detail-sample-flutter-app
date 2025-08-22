import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../domain/errors/app_failure.dart';
import '../view_model/sales_order_view_model.dart';

class SalesOrderScreen extends StatelessWidget {
  const SalesOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SalesOrderViewModel>();
    return PopScope(
      canPop: !vm.hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) {
          return;
        }
        if (vm.hasUnsavedChanges) {
          final discard = await _confirmDiscard(context);
          if (context.mounted && discard) {
            vm.discardChanges();
            if (context.canPop()) {
              context.pop();
            }
          }
        } else {
          if (context.canPop()) { 
            context.pop();
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Sales Orders'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              if (vm.hasUnsavedChanges) {
                final discard = await _confirmDiscard(context);
                if (!discard) return;
                vm.discardChanges();
              }
              if (context.mounted) context.go('/');
            },
          ),
          actions: [
            IconButton(
              tooltip: 'New Order',
              icon: const Icon(Icons.add),
              onPressed: () async {
                if (vm.hasUnsavedChanges) {
                  final discard = await _confirmDiscard(context);
                  if (!discard) return;
                  vm.discardChanges();
                }
                vm.createNewDraft();
              },
            ),
            IconButton(
              tooltip: 'Refresh',
              icon: const Icon(Icons.refresh),
              onPressed: () => context.read<SalesOrderViewModel>().loadOrders(),
            ),
          ],
        ),
        body: ListenableBuilder(
          listenable: vm,
          builder: (context, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 900;
                if (isWide) {
                  return Row(
                    children: [
                      SizedBox(
                        width: 340,
                        child: _MasterList(vm: vm),
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(child: _DetailPane(vm: vm)),
                    ],
                  );
                } else {
                  // Stacked layout on narrow screens
                  return Column(
                    children: [
                      SizedBox(height: 260, child: _MasterList(vm: vm)),
                      const Divider(height: 1),
                      Expanded(child: _DetailPane(vm: vm)),
                    ],
                  );
                }
              },
            );
          },
        ),
      ),
    );
  }
}

class _MasterList extends StatelessWidget {
  final SalesOrderViewModel vm;
  const _MasterList({required this.vm});

  @override
  Widget build(BuildContext context) {
    if (vm.listLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (vm.listError != null) {
      return _ErrorMessage(message: _mapError(vm.listError!));
    }
    final df = DateFormat('yyyy-MM-dd • HH:mm');
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.add),
              onPressed: () async {
                if (vm.hasUnsavedChanges) {
                  final discard = await _confirmDiscard(context);
                  if (!discard) return;
                  vm.discardChanges();
                }
                vm.createNewDraft();
              },
              label: const Text('Create new order'),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Card(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: vm.orders.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final order = vm.orders[index];
                  final selected = vm.selectedOrder?.id == order.id;
                  return ListTile(
                    selected: selected,
                    title: Text(order.customerName.isEmpty ? '(No customer)' : order.customerName),
                    subtitle: Text('Created: ${df.format(order.createdAt)}'),
                    leading: const Icon(Icons.receipt_long),
                    trailing: selected ? const Icon(Icons.check_circle) : null,
                    onTap: () async {
                      if (vm.hasUnsavedChanges && vm.selectedOrder?.id != order.id) {
                        final discard = await _confirmDiscard(context);
                        if (!discard) return;
                        vm.discardChanges();
                      }
                      vm.selectOrder(order);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailPane extends StatefulWidget {
  final SalesOrderViewModel vm;
  const _DetailPane({required this.vm});

  @override
  State<_DetailPane> createState() => _DetailPaneState();
}

class _DetailPaneState extends State<_DetailPane> {
  final _customerCtrl = TextEditingController();
  final _createdCtrl = TextEditingController();
  late final DateFormat _df;

  @override
  void initState() {
    super.initState();
    _df = DateFormat('yyyy-MM-dd HH:mm');
    widget.vm.addListener(_syncFromVm);
    _syncFromVm();
  }

  @override
  void didUpdateWidget(covariant _DetailPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.vm != widget.vm) {
      oldWidget.vm.removeListener(_syncFromVm);
      widget.vm.addListener(_syncFromVm);
      _syncFromVm();
    }
  }

  @override
  void dispose() {
    widget.vm.removeListener(_syncFromVm);
    _customerCtrl.dispose();
    _createdCtrl.dispose();
    super.dispose();
  }

  void _syncFromVm() {
    final ed = widget.vm.editedOrder;
    if (ed == null) {
      // Clear if nothing selected
      if (_customerCtrl.text.isNotEmpty) _customerCtrl.clear();
      if (_createdCtrl.text.isNotEmpty) _createdCtrl.clear();
      return;
    }
    if (_customerCtrl.text != ed.customerName) {
      _customerCtrl.text = ed.customerName;
    }
    final createdText = _df.format(ed.createdAt);
    if (_createdCtrl.text != createdText) {
      _createdCtrl.text = createdText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    final ed = vm.editedOrder;

    if (ed == null) {
      return const Center(
        child: Text(
          'Select an order',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        clipBehavior: Clip.antiAlias,
        // Key by current order id so other UI state (like focus) resets on selection change.
        child: KeyedSubtree(
          key: ValueKey(ed.id),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Order #${ed.id}', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _customerCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Customer name',
                            hintText: 'e.g., Wayne Enterprises',
                          ),
                          onChanged: vm.updateCustomerName,
                        ),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 220,
                        child: TextFormField(
                          controller: _createdCtrl,
                          enabled: false,
                          decoration: const InputDecoration(labelText: 'Creation date'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (vm.detailError != null) ...[
                    _ErrorMessage(message: _mapError(vm.detailError!)),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      FilledButton.icon(
                        onPressed: vm.saving
                            ? null
                            : () async {
                                await vm.save();
                                if (context.mounted && vm.detailError == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Order saved')),
                                  );
                                }
                              },
                        icon: vm.saving
                            ? const SizedBox(
                                width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.save),
                        label: const Text('Save'),
                      ),
                      const SizedBox(width: 12),
                      TextButton(
                        onPressed: vm.hasUnsavedChanges ? vm.discardChanges : null,
                        child: const Text('Discard changes'),
                      ),
                      const Spacer(),
                      if (vm.hasUnsavedChanges)
                        const Chip(
                          avatar: Icon(Icons.edit, size: 16),
                          label: Text('Unsaved changes'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  final String message;
  const _ErrorMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    return Card.outlined(
      color: Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: Theme.of(context).colorScheme.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// === Helpers ===

Future<bool> _confirmDiscard(BuildContext context) async {
  return await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Discard changes?'),
          content: const Text('You have unsaved changes. Do you want to discard them?'),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Discard')),
          ],
        ),
      ) ??
      false;
}

String _mapError(AppFailure failure) {
  return failure.when(
    storage: (message) => message ?? 'Storage error. Please try again.',
    validation: (field, message) {
      if (field == 'customerName') {
        return message ?? 'Please enter a valid customer name.';
      }
      return message ?? 'Validation error.';
    },
    notFound: (id) => 'Item not found${id != null ? ' ($id)' : ''}.',
    unknown: (message) => message ?? 'Something went wrong.',
  );
}
