import 'package:flutter/material.dart';
import 'package:laundryflow_mobile/domain/models/app_user.dart';
import 'package:laundryflow_mobile/ui/core/formatters.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_header.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_tokens.dart';
import 'package:laundryflow_mobile/ui/features/orders/view_models/orders_view_model.dart';
import 'package:laundryflow_mobile/ui/features/orders/views/order_detail_view.dart';
import 'package:laundryflow_mobile/ui/features/owner/widgets/edit_tarif_dialog.dart';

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
                                for (
                                  var i = 0;
                                  i < unpaidOrders.length;
                                  i++
                                ) ...[
                                  if (i > 0)
                                    const Divider(
                                      height: 1,
                                      color: SyaqilTokens.colorBorder,
                                    ),
                                  ListTile(
                                    dense: true,
                                    onTap: () =>
                                        Navigator.of(context).push<void>(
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
                                for (
                                  var i = 0;
                                  i < viewModel.services.length;
                                  i++
                                ) ...[
                                  if (i > 0)
                                    const Divider(
                                      height: 1,
                                      color: SyaqilTokens.colorBorder,
                                    ),
                                  ServiceRateRow(
                                    service: viewModel.services[i],
                                    onEdit: () => showEditTarifDialog(
                                      context: context,
                                      service: viewModel.services[i],
                                      viewModel: viewModel,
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
}
