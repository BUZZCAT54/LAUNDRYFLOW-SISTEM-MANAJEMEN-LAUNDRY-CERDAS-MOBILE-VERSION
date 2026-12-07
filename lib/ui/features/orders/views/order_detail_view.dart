import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:laundryflow_mobile/data/services/whatsapp_service.dart';
import 'package:laundryflow_mobile/domain/models/laundry_order.dart';
import 'package:laundryflow_mobile/ui/core/formatters.dart';
import 'package:laundryflow_mobile/ui/core/status_badge.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_tokens.dart';
import 'package:laundryflow_mobile/ui/features/orders/view_models/orders_view_model.dart';
import 'package:laundryflow_mobile/ui/features/orders/widgets/order_progress_card.dart';
import 'package:laundryflow_mobile/ui/features/orders/widgets/settle_payment_dialog.dart';

/// Layar 4: Detail Nota Digital, Progres 4 Tahap Cucian & Kirim WhatsApp.
class OrderDetailView extends StatelessWidget {
  const OrderDetailView({
    super.key,
    required this.orderId,
    required this.viewModel,
    this.whatsAppService = const WhatsAppService(),
  });

  final int orderId;
  final OrdersViewModel viewModel;
  final WhatsAppService whatsAppService;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final order = viewModel.findOrderById(orderId);
        if (order == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Nota')),
            body: const Center(child: Text('Data nota tidak ditemukan.')),
          );
        }

        final waButtonLabel = order.status == OrderStatus.siapAmbil
            ? 'Kirim Kabar Siap Ambil (WA)'
            : 'Kirim Nota ke WhatsApp';
        final waPreview = whatsAppService.buildMessage(order);

        return Scaffold(
          appBar: AppBar(
            title: Text('Nota #${order.code}'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: StatusPill.forOrderStatus(order.status),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OrderProgressCard(
                      order: order,
                      onAdvanceStatus: () async {
                        final updated = await viewModel.advanceStatus(order);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Status ${updated.code} diperbarui menjadi ${updated.status.label}.',
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    _buildReceiptCard(context, order),
                    const SizedBox(height: 14),
                    _buildWhatsAppCard(
                      context,
                      order,
                      waButtonLabel,
                      waPreview,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildReceiptCard(BuildContext context, LaundryOrder order) {
    final qty = formatWeight(order.weight, order.serviceUnit);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Rincian Nota Digital',
              style: TextStyle(
                color: SyaqilTokens.colorInk,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            _InfoRow('Pelanggan', order.customerName),
            _InfoRow('WhatsApp', order.customerPhone),
            _InfoRow(
              'Layanan',
              '${order.serviceName} ($qty x ${formatRupiah(order.unitPrice)})',
            ),
            _InfoRow('Metode Bayar', order.paymentMethod.label),
            _InfoRow('Tanggal Masuk', formatFullDateTime(order.createdAt)),
            _InfoRow(
              'Estimasi Selesai',
              formatFullDateTime(order.estimatedDone),
            ),
            const Divider(height: 24, color: SyaqilTokens.colorBorder),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Tagihan',
                        style: TextStyle(
                          color: SyaqilTokens.colorSlate,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        formatRupiah(order.totalAmount),
                        style: const TextStyle(
                          color: SyaqilTokens.colorInk,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (order.changeAmount > 0)
                        Text(
                          'Kembalian: ${formatRupiah(order.changeAmount)}',
                          style: const TextStyle(
                            color: SyaqilTokens.colorSlate,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusPill.forPaymentStatus(order.paymentStatus),
              ],
            ),
            if (!order.isPaid) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('mark_paid_button'),
                  onPressed: () => showSettlePaymentDialog(
                    context: context,
                    order: order,
                    viewModel: viewModel,
                  ),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                  icon: const Icon(Icons.payments_outlined, size: 18),
                  label: const Text('Tandai Lunas'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWhatsAppCard(
    BuildContext context,
    LaundryOrder order,
    String buttonLabel,
    String preview,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Kirim Informasi ke Pelanggan',
              style: TextStyle(
                color: SyaqilTokens.colorInk,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: SyaqilTokens.colorBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: SyaqilTokens.colorBorder),
              ),
              child: Text(
                preview,
                style: const TextStyle(
                  color: SyaqilTokens.colorSlate,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    key: const Key('send_whatsapp_button'),
                    onPressed: () async {
                      final ok = await whatsAppService.openWhatsApp(order);
                      if (!ok && context.mounted) {
                        await Clipboard.setData(ClipboardData(text: preview));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'WhatsApp tidak tersedia. Pesan nota disalin ke clipboard.',
                            ),
                          ),
                        );
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: SyaqilTokens.colorWhatsApp,
                    ),
                    icon: const Icon(Icons.chat_outlined, size: 18),
                    label: Text(
                      buttonLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.outlined(
                  tooltip: 'Salin teks nota',
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: preview));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Teks nota disalin.')),
                    );
                  },
                  icon: const Icon(Icons.copy, size: 18),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: const TextStyle(
                color: SyaqilTokens.colorSlate,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: SyaqilTokens.colorInk,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
