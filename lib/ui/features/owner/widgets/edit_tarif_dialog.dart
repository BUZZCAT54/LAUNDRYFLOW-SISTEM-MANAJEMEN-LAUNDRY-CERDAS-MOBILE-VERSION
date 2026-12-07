import 'package:flutter/material.dart';
import 'package:laundryflow_mobile/domain/models/laundry_service.dart';
import 'package:laundryflow_mobile/ui/core/formatters.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_tokens.dart';
import 'package:laundryflow_mobile/ui/features/orders/view_models/orders_view_model.dart';

/// Baris daftar tarif layanan disertai tombol Ubah (khusus Owner).
class ServiceRateRow extends StatelessWidget {
  const ServiceRateRow({
    super.key,
    required this.service,
    required this.onEdit,
  });

  final LaundryService service;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: const TextStyle(
                    color: SyaqilTokens.colorInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${formatRupiah(service.price)} / ${service.unit}',
                  style: const TextStyle(
                    color: SyaqilTokens.colorSlate,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            key: Key('edit_tarif_${service.id}'),
            onPressed: onEdit,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(64, 36),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              side: const BorderSide(color: SyaqilTokens.colorBorder),
            ),
            child: const Text('Ubah'),
          ),
        ],
      ),
    );
  }
}

/// Dialog pembaruan tarif layanan ke SQLite.
Future<void> showEditTarifDialog({
  required BuildContext context,
  required LaundryService service,
  required OrdersViewModel viewModel,
}) async {
  final priceController = TextEditingController(text: service.price.toString());

  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('Ubah Tarif ${service.name}'),
      content: TextField(
        key: const Key('edit_tarif_price_field'),
        controller: priceController,
        keyboardType: TextInputType.number,
        autofocus: true,
        decoration: InputDecoration(
          labelText: 'Harga per ${service.unit}',
          prefixText: 'Rp ',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('save_tarif_button'),
          onPressed: () async {
            final parsed = int.tryParse(priceController.text.trim());
            if (parsed == null || parsed <= 0) return;
            await viewModel.updateServicePrice(
              serviceId: service.id,
              newPrice: parsed,
            );
            if (dialogContext.mounted) Navigator.of(dialogContext).pop();
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
}
