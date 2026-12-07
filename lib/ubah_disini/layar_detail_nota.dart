import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:laundryflow_mobile/sistem/komponen_umum.dart';
import 'package:laundryflow_mobile/sistem/tema_aplikasi.dart';
import 'package:laundryflow_mobile/sistem/whatsapp_helper.dart';
import 'package:laundryflow_mobile/ubah_disini/logika_aplikasi.dart';
import 'package:laundryflow_mobile/ubah_disini/model_data.dart';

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
                    _buildProgressCard(context, order),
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

  // Progres 4 tahap & tombol naikkan status (tambah dialog konfirmasi di sini untuk LC-04)
  Widget _buildProgressCard(BuildContext context, LaundryOrder order) {
    const stages = [
      OrderStatus.antri,
      OrderStatus.dicuci,
      OrderStatus.disetrika,
      OrderStatus.siapAmbil,
    ];
    final nextLabel = order.status.nextActionLabel;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Status Pengerjaan Cucian',
              style: TextStyle(
                color: SyaqilTokens.colorInk,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                for (var i = 0; i < stages.length; i++) ...[
                  Expanded(
                    child: _buildStepNode(
                      label: stages[i].label,
                      reached: order.status.stepIndex >= stages[i].stepIndex,
                      current: order.status == stages[i],
                    ),
                  ),
                  if (i < stages.length - 1)
                    Expanded(
                      flex: 0,
                      child: Container(
                        width: 14,
                        height: 2,
                        margin: const EdgeInsets.only(bottom: 18),
                        color: order.status.stepIndex > i
                            ? SyaqilTokens.colorPrimary
                            : SyaqilTokens.colorBorder,
                      ),
                    ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            if (nextLabel != null)
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('advance_status_button'),
                  onPressed: () async {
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
                  child: Text(nextLabel),
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: SyaqilTokens.colorGreenSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Cucian sudah diambil dan masuk arsip Riwayat.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: SyaqilTokens.colorGreenInk,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepNode({
    required String label,
    required bool reached,
    required bool current,
  }) {
    return Column(
      children: [
        CircleAvatar(
          radius: 13,
          backgroundColor: reached
              ? SyaqilTokens.colorPrimary
              : SyaqilTokens.colorBg,
          child: Icon(
            current ? Icons.radio_button_checked : Icons.check,
            size: 14,
            color: reached ? SyaqilTokens.colorWhite : SyaqilTokens.colorSlate,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: reached ? SyaqilTokens.colorInk : SyaqilTokens.colorSlate,
            fontSize: 11,
            fontWeight: current ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // Rincian nota digital & pelunasan (tampilkan atribut baru di sini untuk LC-06)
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
            _buildInfoRow('Pelanggan', order.customerName),
            _buildInfoRow('WhatsApp', order.customerPhone),
            _buildInfoRow(
              'Layanan',
              '${order.serviceName} ($qty x ${formatRupiah(order.unitPrice)})',
            ),
            _buildInfoRow('Metode Bayar', order.paymentMethod.label),
            _buildInfoRow('Tanggal Masuk', formatFullDateTime(order.createdAt)),
            _buildInfoRow(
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
                  onPressed: () => _showSettlePaymentDialog(context, order),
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

  Widget _buildInfoRow(String label, String value) {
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

  Future<void> _showSettlePaymentDialog(
    BuildContext context,
    LaundryOrder order,
  ) async {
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
}
