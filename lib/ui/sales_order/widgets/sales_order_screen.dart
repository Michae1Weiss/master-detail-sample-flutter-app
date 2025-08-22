import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../domain/errors/app_failure.dart';
import '../../../domain/models/sales_order_position/sales_order_position.dart';
import '../view_model/sales_order_view_model.dart';

class SalesOrderScreen extends StatelessWidget {
  const SalesOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SalesOrderViewModel>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;

        return PopScope(
          canPop: !vm.hasUnsavedChanges,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            if (vm.hasUnsavedChanges) {
              final discard = await _confirmDiscard(context);
              if (discard) {
                vm.discardChanges();
                if (context.canPop()) context.pop();
              }
            } else {
              if (context.canPop()) context.pop();
            }
          },
          child: Scaffold(
            resizeToAvoidBottomInset: true,
            // Drawer only on small screens
            drawer: isWide
                ? null
                : Drawer(
                    child: SafeArea(
                      child: _MasterList(
                        vm: vm,
                        inDrawer: true,
                        onAfterSelect: () => Navigator.of(context).pop(), // close drawer after pick
                      ),
                    ),
                  ),
            appBar: AppBar(
              title: const Text('Sales Orders'),
              leading: isWide
                  ? IconButton(
                      icon: const Icon(Icons.arrow_back),
                      tooltip: 'Home',
                      onPressed: () async {
                        if (vm.hasUnsavedChanges) {
                          final discard = await _confirmDiscard(context);
                          if (!discard) return;
                          vm.discardChanges();
                        }
                        if (context.mounted) context.go('/');
                      },
                    )
                  : Builder(
                      builder: (ctx) => IconButton(
                        icon: const Icon(Icons.menu),
                        tooltip: 'Open orders',
                        onPressed: () => Scaffold.of(ctx).openDrawer(),
                      ),
                    ),
              actions: [
                // Keep New + Refresh actions on all sizes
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
                // Provide explicit Home button on small screens (no back arrow there)
                if (!isWide)
                  IconButton(
                    tooltip: 'Home',
                    icon: const Icon(Icons.home_outlined),
                    onPressed: () async {
                      if (vm.hasUnsavedChanges) {
                        final discard = await _confirmDiscard(context);
                        if (!discard) return;
                        vm.discardChanges();
                      }
                      if (context.mounted) context.go('/');
                    },
                  ),
              ],
            ),
            body: isWide
                ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 340, child: _MasterList(vm: vm)),
                      const VerticalDivider(width: 1),
                      Expanded(child: _DetailPane(vm: vm)),
                    ],
                  )
                : _DetailPane(vm: vm), // small: only detail; list in drawer
          ),
        );
      },
    );
  }
}

class _MasterList extends StatelessWidget {
  final SalesOrderViewModel vm;
  final VoidCallback? onAfterSelect;
  final bool inDrawer;

  const _MasterList({
    required this.vm,
    this.onAfterSelect,
    this.inDrawer = false,
  });

  @override
  Widget build(BuildContext context) {
    if (vm.listLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (vm.listError != null) {
      return _ErrorMessage(message: _mapError(vm.listError!));
    }
    final df = DateFormat('yyyy-MM-dd • HH:mm');

    final content = Column(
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
              onAfterSelect?.call();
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
                    onAfterSelect?.call();
                  },
                );
              },
            ),
          ),
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(12, inDrawer ? 12 : 12, 12, 12),
      child: content,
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

  // Controllers per position id
  final Map<String, TextEditingController> _posNameCtrls = {};
  final Map<String, TextEditingController> _posQtyCtrls = {};
  final Map<String, TextEditingController> _posPriceCtrls = {};

  late final DateFormat _df;
  final NumberFormat _currency = NumberFormat.simpleCurrency(decimalDigits: 2);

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
    for (final c in _posNameCtrls.values) c.dispose();
    for (final c in _posQtyCtrls.values) c.dispose();
    for (final c in _posPriceCtrls.values) c.dispose();
    super.dispose();
  }

  void _syncFromVm() {
    final ed = widget.vm.editedOrder;

    // Header fields
    if (ed == null) {
      if (_customerCtrl.text.isNotEmpty) _customerCtrl.clear();
      if (_createdCtrl.text.isNotEmpty) _createdCtrl.clear();
      _syncPositionControllers(const []);
      setState(() {});
      return;
    }
    if (_customerCtrl.text != ed.customerName) {
      _customerCtrl.text = ed.customerName;
    }
    final createdText = _df.format(ed.createdAt);
    if (_createdCtrl.text != createdText) {
      _createdCtrl.text = createdText;
    }

    // Positions
    _syncPositionControllers(ed.positions);
    setState(() {});
  }

  void _syncPositionControllers(List<SalesOrderPosition> positions) {
    // Remove controllers that no longer exist
    final existingIds = positions.map((p) => p.id).toSet();
    _posNameCtrls.keys.where((id) => !existingIds.contains(id)).toList().forEach((id) {
      _posNameCtrls.remove(id)?.dispose();
      _posQtyCtrls.remove(id)?.dispose();
      _posPriceCtrls.remove(id)?.dispose();
    });
    // Ensure controllers for each position and sync values
    for (final p in positions) {
      _posNameCtrls.putIfAbsent(p.id, () => TextEditingController());
      _posQtyCtrls.putIfAbsent(p.id, () => TextEditingController());
      _posPriceCtrls.putIfAbsent(p.id, () => TextEditingController());

      final nameCtrl = _posNameCtrls[p.id]!;
      final qtyCtrl = _posQtyCtrls[p.id]!;
      final priceCtrl = _posPriceCtrls[p.id]!;

      if (nameCtrl.text != p.productName) nameCtrl.text = p.productName;
      final qtyText = p.quantity.toString();
      if (qtyCtrl.text != qtyText) qtyCtrl.text = qtyText;
      final priceText = p.price.toStringAsFixed(2);
      if (priceCtrl.text != priceText) priceCtrl.text = priceText;
    }
  }

  String _formatPriceInput(double value) => value.toStringAsFixed(2);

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

    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: KeyedSubtree(
            key: ValueKey(ed.id), // reset peripheral UI state on order switch
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.only(bottom: bottomInset + 24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 920),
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
                          const SizedBox(height: 20),

                          // === Positions Editor ===
                          Row(
                            children: [
                              Text('Positions', style: Theme.of(context).textTheme.titleMedium),
                              const Spacer(),
                              FilledButton.icon(
                                onPressed: vm.addPosition,
                                icon: const Icon(Icons.add),
                                label: const Text('Add position'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _PositionsList(
                            isWide: MediaQuery.of(context).size.width >= 900,
                            positionIds: vm.positions.map((p) => p.id).toList(),
                            nameCtrls: _posNameCtrls,
                            qtyCtrls: _posQtyCtrls,
                            priceCtrls: _posPriceCtrls,
                            onNameChanged: (id, text) => vm.updatePosition(id: id, productName: text),
                            onQtyChanged: (id, text) {
                              final v = int.tryParse(text.trim());
                              if (v != null) vm.updatePosition(id: id, quantity: v);
                            },
                            onPriceChanged: (id, text) {
                              final v = double.tryParse(text.trim().replaceAll(',', '.'));
                              if (v != null) vm.updatePosition(id: id, price: v);
                            },
                            onDelete: vm.removePosition,
                            currency: _currency,
                          ),

                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              'Total: ${_currency.format(vm.total)}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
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
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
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
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PositionsList extends StatelessWidget {
  final bool isWide;
  final List<String> positionIds;
  final Map<String, TextEditingController> nameCtrls;
  final Map<String, TextEditingController> qtyCtrls;
  final Map<String, TextEditingController> priceCtrls;
  final void Function(String id, String text) onNameChanged;
  final void Function(String id, String text) onQtyChanged;
  final void Function(String id, String text) onPriceChanged;
  final void Function(String id) onDelete;
  final NumberFormat currency;

  const _PositionsList({
    required this.isWide,
    required this.positionIds,
    required this.nameCtrls,
    required this.qtyCtrls,
    required this.priceCtrls,
    required this.onNameChanged,
    required this.onQtyChanged,
    required this.onPriceChanged,
    required this.onDelete,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    if (positionIds.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).dividerColor, style: BorderStyle.solid),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text('No positions yet. Click "Add position" to create one.'),
      );
    }

    return Column(
      children: [
        if (isWide)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: const [
                Expanded(flex: 6, child: Text('Product')),
                SizedBox(width: 12),
                SizedBox(width: 100, child: Text('Qty')),
                SizedBox(width: 12),
                SizedBox(width: 140, child: Text('Price')),
                SizedBox(width: 12),
                SizedBox(width: 120, child: Text('Line total')),
                SizedBox(width: 8),
                SizedBox(width: 48),
              ],
            ),
          ),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: positionIds.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final id = positionIds[index];
            final nameCtrl = nameCtrls[id]!;
            final qtyCtrl = qtyCtrls[id]!;
            final priceCtrl = priceCtrls[id]!;

            final qty = int.tryParse(qtyCtrl.text) ?? 0;
            final price = double.tryParse(priceCtrl.text.replaceAll(',', '.')) ?? 0.0;
            final lineTotal = price * qty;

            if (isWide) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: TextFormField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(labelText: 'Product'),
                          onChanged: (t) => onNameChanged(id, t),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 100,
                        child: TextFormField(
                          controller: qtyCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Qty'),
                          onChanged: (t) => onQtyChanged(id, t),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 140,
                        child: TextFormField(
                          controller: priceCtrl,
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true, signed: false),
                          decoration: const InputDecoration(labelText: 'Price'),
                          onChanged: (t) => onPriceChanged(id, t),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(width: 120, child: Text(currency.format(lineTotal))),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Delete',
                        onPressed: () => onDelete(id),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
              );
            } else {
              // Mobile-friendly stacked card
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(labelText: 'Product'),
                        onChanged: (t) => onNameChanged(id, t),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: qtyCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Qty'),
                              onChanged: (t) => onQtyChanged(id, t),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: priceCtrl,
                              keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true, signed: false),
                              decoration: const InputDecoration(labelText: 'Price'),
                              onChanged: (t) => onPriceChanged(id, t),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text('Line total: ${currency.format(lineTotal)}'),
                          const Spacer(),
                          IconButton(
                            tooltip: 'Delete',
                            onPressed: () => onDelete(id),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }
          },
        ),
      ],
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