import 'package:flutter/material.dart';
import 'package:laundryflow_mobile/domain/models/app_user.dart';
import 'package:laundryflow_mobile/domain/models/laundry_service.dart';
import 'package:laundryflow_mobile/ui/core/formatters.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_header.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_tokens.dart';
import 'package:laundryflow_mobile/ui/features/orders/view_models/orders_view_model.dart';
import 'package:laundryflow_mobile/ui/features/orders/views/order_detail_view.dart';

/// Layar 6: Laporan Omzet & Kelola Tarif Layanan (Khusus Owner/Admin).
class OwnerReportView extends StatelessWidget {
  const OwnerReportView({
    super.key,
    required this.user,
    required this.viewModel,
  });

  final AppUser user;
  final OrdersViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    if (!user.isOwner) {
      return const Center(
        child: Text('Halaman Laporan & Tarif hanya dapat diakses Owner.'),
      );
    }

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final period = viewModel.reportPeriod;
        final paidOrders = viewModel.reportPaidOrders;
        final unpaidOrders = viewModel.allUnpaidOrders;

        return Column(
          children: [
            SyaqilBlueHeader(
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Laporan & Tarif',
                      style: TextStyle(
                        color: SyaqilTokens.colorWhite,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: SyaqilTokens.colorAccentLime,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Khusus Owner',
                      style: TextStyle(
                        color: SyaqilTokens.colorInk,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: SyaqilTokens.maxContentWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final p in HistoryPeriod.values)
                              ChoiceChip(
                                selected: period == p,
                                onSelected: (_) => viewModel.setReportPeriod(p),
                                label: Text(p.label),
                                selectedColor: SyaqilTokens.colorPrimarySoft,
                                showCheckmark: false,
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Kas Masuk ${period.label} (${paidOrders.length} Order Lunas)',
                                  style: const TextStyle(
                                    color: SyaqilTokens.colorSlate,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  formatRupiah(viewModel.reportPaidTotal),
                                  key: const Key('report_revenue_text'),
                                  style: const TextStyle(
                                    color: SyaqilTokens.colorPrimary,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Total Order',
                                        style: TextStyle(
                                          color: SyaqilTokens.colorSlate,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${viewModel.reportOrders.length} Order',
                                        style: const TextStyle(
                                          color: SyaqilTokens.colorInk,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: SyaqilTokens.colorAmberSoft,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFFFCD34D),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Belum Lunas (${unpaidOrders.length})',
                                      style: const TextStyle(
                                        color: SyaqilTokens.colorAmberInk,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      formatRupiah(viewModel.totalReceivable),
                                      style: const TextStyle(
                                        color: SyaqilTokens.colorAmberInk,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (unpaidOrders.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Card(
                            child: Column(
                              children: [
                                for (var i = 0; i < unpaidOrders.length; i++) ...[
                                  if (i > 0)
                                    const Divider(
                                      height: 1,
                                      color: SyaqilTokens.colorBorder,
                                    ),
                                  ListTile(
                                    dense: true,
                                    onTap: () => Navigator.of(context).push<void>(
                                      MaterialPageRoute<void>(
                                        builder: (_) => OrderDetailView(
                                          orderId: unpaidOrders[i].id,
                                          viewModel: viewModel,
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      '${unpaidOrders[i].code} • ${unpaidOrders[i].customerName} (Belum Lunas)',
                                      style: const TextStyle(
                                        color: SyaqilTokens.colorInk,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    trailing: Text(
                                      formatRupiah(unpaidOrders[i].totalAmount),
                                      style: const TextStyle(
                                        color: SyaqilTokens.colorAmberInk,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Kelola Tarif Layanan',
                                  style: TextStyle(
                                    color: SyaqilTokens.colorInk,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                for (var i = 0;
                                    i < viewModel.services.length;
                                    i++) ...[
                                  if (i > 0)
                                    const Divider(
                                      height: 1,
                                      color: SyaqilTokens.colorBorder,
                                    ),
                                  _ServiceRateRow(
                                    service: viewModel.services[i],
                                    onEdit: () => _showEditTarifDialog(
                                      context,
                                      viewModel.services[i],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showEditTarifDialog(
    BuildContext context,
    LaundryService service,
  ) async {
    final priceController = TextEditingController(
      text: service.price.toString(),
    );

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
}

class _ServiceRateRow extends StatelessWidget {
  const _ServiceRateRow({required this.service, required this.onEdit});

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
