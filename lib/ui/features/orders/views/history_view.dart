import 'package:flutter/material.dart';
import 'package:laundryflow_mobile/domain/models/app_user.dart';
import 'package:laundryflow_mobile/domain/models/laundry_order.dart';
import 'package:laundryflow_mobile/ui/core/formatters.dart';
import 'package:laundryflow_mobile/ui/core/status_badge.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_header.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_tokens.dart';
import 'package:laundryflow_mobile/ui/features/orders/view_models/orders_view_model.dart';
import 'package:laundryflow_mobile/ui/features/orders/views/order_detail_view.dart';

/// Layar 5: Riwayat Transaksi Selesai berdasarkan periode waktu.
class HistoryView extends StatelessWidget {
  const HistoryView({
    super.key,
    required this.user,
    required this.viewModel,
  });

  final AppUser user;
  final OrdersViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final items = viewModel.completedOrders;
        return Column(
          children: [
            SyaqilBlueHeader(
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Riwayat Transaksi',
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
                      color: SyaqilTokens.colorPrimaryDark,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      user.role.label,
                      style: const TextStyle(
                        color: SyaqilTokens.colorWhite,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: SyaqilTokens.maxContentWidth,
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                        child: SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final period in HistoryPeriod.values)
                                ChoiceChip(
                                  selected: viewModel.historyPeriod == period,
                                  onSelected: (_) =>
                                      viewModel.setHistoryPeriod(period),
                                  label: Text(
                                    period == HistoryPeriod.hariIni
                                        ? '${period.label} (${viewModel.countCompletedFor(period)})'
                                        : period.label,
                                  ),
                                  selectedColor: SyaqilTokens.colorPrimarySoft,
                                  showCheckmark: false,
                                ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: items.isEmpty
                            ? const Center(
                                child: Text(
                                  'Belum ada transaksi selesai di periode ini.',
                                  style: TextStyle(
                                    color: SyaqilTokens.colorSlate,
                                  ),
                                ),
                              )
                            : LayoutBuilder(
                                builder: (context, constraints) {
                                  final useGrid =
                                      constraints.maxWidth >
                                      SyaqilTokens.largeScreenBreakpoint;
                                  if (useGrid) {
                                    return GridView.builder(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        6,
                                        16,
                                        20,
                                      ),
                                      gridDelegate:
                                          const SliverGridDelegateWithMaxCrossAxisExtent(
                                            maxCrossAxisExtent: 430,
                                            mainAxisExtent: 120,
                                            crossAxisSpacing: 12,
                                            mainAxisSpacing: 12,
                                          ),
                                      itemCount: items.length,
                                      itemBuilder: (_, index) => _HistoryCard(
                                        order: items[index],
                                        onTap: () => _openDetail(
                                          context,
                                          items[index],
                                        ),
                                      ),
                                    );
                                  }

                                  return ListView.separated(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      6,
                                      16,
                                      20,
                                    ),
                                    itemCount: items.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 10),
                                    itemBuilder: (_, index) => _HistoryCard(
                                      order: items[index],
                                      onTap: () =>
                                          _openDetail(context, items[index]),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _openDetail(BuildContext context, LaundryOrder order) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            OrderDetailView(orderId: order.id, viewModel: viewModel),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.order, required this.onTap});

  final LaundryOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${order.code} • ${order.customerName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: SyaqilTokens.colorInk,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusPill.forOrderStatus(order.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${order.serviceName} • ${formatWeight(order.weight, order.serviceUnit)}',
                style: const TextStyle(
                  color: SyaqilTokens.colorSlate,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    formatRupiah(order.totalAmount),
                    style: const TextStyle(
                      color: SyaqilTokens.colorInk,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  StatusPill.forPaymentStatus(order.paymentStatus),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
