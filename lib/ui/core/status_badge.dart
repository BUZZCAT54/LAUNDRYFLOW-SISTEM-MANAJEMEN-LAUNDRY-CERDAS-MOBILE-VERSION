import 'package:flutter/material.dart';

import '../../domain/models/laundry_order.dart';
import 'syaqil_tokens.dart';

/// Lencana status ringkas yang konsisten di seluruh layar antrean, nota, dan riwayat.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  factory StatusPill.forOrderStatus(OrderStatus status) {
    return switch (status) {
      OrderStatus.antri => const StatusPill(
        label: 'Antri',
        backgroundColor: SyaqilTokens.colorBg,
        textColor: SyaqilTokens.colorSlate,
      ),
      OrderStatus.dicuci => const StatusPill(
        label: 'Dicuci',
        backgroundColor: SyaqilTokens.colorPrimarySoft,
        textColor: SyaqilTokens.colorPrimaryDark,
      ),
      OrderStatus.disetrika => const StatusPill(
        label: 'Disetrika',
        backgroundColor: SyaqilTokens.colorAmberSoft,
        textColor: SyaqilTokens.colorAmberInk,
      ),
      OrderStatus.siapAmbil => const StatusPill(
        label: 'Siap Ambil',
        backgroundColor: SyaqilTokens.colorGreenSoft,
        textColor: SyaqilTokens.colorGreenInk,
      ),
      OrderStatus.selesai => const StatusPill(
        label: 'Selesai',
        backgroundColor: SyaqilTokens.colorGreenSoft,
        textColor: SyaqilTokens.colorGreenInk,
      ),
    };
  }

  factory StatusPill.forPaymentStatus(PaymentStatus paymentStatus) {
    if (paymentStatus == PaymentStatus.paid) {
      return const StatusPill(
        label: 'Lunas',
        backgroundColor: SyaqilTokens.colorGreenSoft,
        textColor: SyaqilTokens.colorGreenInk,
      );
    }
    return const StatusPill(
      label: 'Belum Lunas',
      backgroundColor: SyaqilTokens.colorAmberSoft,
      textColor: SyaqilTokens.colorAmberInk,
    );
  }

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
