import 'package:flutter/material.dart';
import 'package:laundryflow_mobile/domain/models/laundry_order.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_tokens.dart';

/// Kartu progres 4 tahap cucian (`Antri -> Dicuci -> Disetrika -> Siap Ambil -> Selesai`).
class OrderProgressCard extends StatelessWidget {
  const OrderProgressCard({
    super.key,
    required this.order,
    required this.onAdvanceStatus,
  });

  final LaundryOrder order;
  final VoidCallback onAdvanceStatus;

  @override
  Widget build(BuildContext context) {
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
                    child: _StepNode(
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
                  onPressed: onAdvanceStatus,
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
}

class _StepNode extends StatelessWidget {
  const _StepNode({
    required this.label,
    required this.reached,
    required this.current,
  });

  final String label;
  final bool reached;
  final bool current;

  @override
  Widget build(BuildContext context) {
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
}
