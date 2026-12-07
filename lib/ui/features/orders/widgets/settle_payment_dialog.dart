import 'package:flutter/material.dart';
import 'package:laundryflow_mobile/domain/models/laundry_order.dart';
import 'package:laundryflow_mobile/ui/core/formatters.dart';
import 'package:laundryflow_mobile/ui/features/orders/view_models/orders_view_model.dart';

/// Dialog pelunasan tagihan order (`Tunai` atau `QRIS`).
Future<void> showSettlePaymentDialog({
  required BuildContext context,
  required LaundryOrder order,
  required OrdersViewModel viewModel,
}) async {
  var selected = PaymentMethod.cash;
  final cashController = TextEditingController(
    text: order.totalAmount.toString(),
  );

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setLocalState) => AlertDialog(
        title: Text('Pelunasan ${order.code}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total tagihan: ${formatRupiah(order.totalAmount)}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Tunai'),
                  selected: selected == PaymentMethod.cash,
                  onSelected: (_) =>
                      setLocalState(() => selected = PaymentMethod.cash),
                ),
                ChoiceChip(
                  label: const Text('QRIS'),
                  selected: selected == PaymentMethod.qris,
                  onSelected: (_) =>
                      setLocalState(() => selected = PaymentMethod.qris),
                ),
              ],
            ),
            if (selected == PaymentMethod.cash) ...[
              const SizedBox(height: 12),
              TextField(
                controller: cashController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nominal Uang Diterima',
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              final paid =
                  int.tryParse(cashController.text) ?? order.totalAmount;
              await viewModel.markPaid(
                order,
                method: selected,
                paidAmount: paid,
              );
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
            },
            child: const Text('Simpan Lunas'),
          ),
        ],
      ),
    ),
  );
}
