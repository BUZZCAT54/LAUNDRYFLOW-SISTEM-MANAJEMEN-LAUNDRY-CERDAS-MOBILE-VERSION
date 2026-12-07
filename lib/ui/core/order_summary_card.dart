import 'package:flutter/material.dart';

import '../../domain/models/laundry_order.dart';
import 'formatters.dart';
import 'status_badge.dart';
import 'syaqil_tokens.dart';

/// Kartu ringkasan order bersama untuk layar Beranda Antrean dan Riwayat Transaksi.
class OrderSummaryCard extends StatelessWidget {
  const OrderSummaryCard({super.key, required this.order, required this.onTap});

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
