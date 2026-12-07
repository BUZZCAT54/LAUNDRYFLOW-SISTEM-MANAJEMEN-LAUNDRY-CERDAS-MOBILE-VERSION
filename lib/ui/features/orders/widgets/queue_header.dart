import 'package:flutter/material.dart';
import 'package:laundryflow_mobile/domain/models/app_user.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_header.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_tokens.dart';
import 'package:laundryflow_mobile/ui/features/orders/view_models/orders_view_model.dart';

/// Header biru Beranda Antrean berisi info peran aktif, jumlah antrean, dan tombol Order Baru.
class QueueHeader extends StatelessWidget {
  const QueueHeader({
    super.key,
    required this.user,
    required this.activeCount,
    required this.onCreateOrder,
    required this.onLogout,
  });

  final AppUser user;
  final int activeCount;
  final VoidCallback onCreateOrder;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return SyaqilBlueHeader(
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: SyaqilTokens.colorPrimaryDark,
                child: Icon(
                  Icons.local_laundry_service,
                  size: 20,
                  color: SyaqilTokens.colorWhite,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'SYAQIL LAUNDRY',
                      style: TextStyle(
                        color: SyaqilTokens.colorWhite,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                    Text(
                      '${user.role.label}: ${user.fullName}',
                      style: const TextStyle(
                        color: SyaqilTokens.colorPrimarySoft,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Material(
                color: SyaqilTokens.colorPrimaryDark,
                borderRadius: BorderRadius.circular(10),
                child: IconButton(
                  key: const Key('logout_button'),
                  tooltip: 'Keluar akun',
                  onPressed: onLogout,
                  icon: const Icon(
                    Icons.logout,
                    color: SyaqilTokens.colorWhite,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Antrean Aktif',
                      style: TextStyle(
                        color: SyaqilTokens.colorWhite,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '$activeCount order perlu diproses',
                      style: const TextStyle(
                        color: SyaqilTokens.colorPrimarySoft,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                key: const Key('new_order_button'),
                onPressed: onCreateOrder,
                style: FilledButton.styleFrom(
                  backgroundColor: SyaqilTokens.colorAccentLime,
                  foregroundColor: SyaqilTokens.colorInk,
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Order Baru'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Baris chip filter status antrean dengan penghitung jumlah per kategori.
class QueueFilterBar extends StatelessWidget {
  const QueueFilterBar({super.key, required this.viewModel});

  final OrdersViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final counts = {
      QueueFilter.semua: viewModel.activeCount,
      QueueFilter.proses: viewModel.processCount,
      QueueFilter.siap: viewModel.readyCount,
      QueueFilter.belumLunas: viewModel.unpaidActiveCount,
    };

    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: QueueFilter.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final filter = QueueFilter.values[index];
          final selected = viewModel.queueFilter == filter;
          final count = counts[filter] ?? 0;
          return ChoiceChip(
            selected: selected,
            onSelected: (_) => viewModel.setQueueFilter(filter),
            label: Text('${filter.label} ($count)'),
            selectedColor: SyaqilTokens.colorPrimarySoft,
            backgroundColor: SyaqilTokens.colorWhite,
            side: BorderSide(
              color: selected
                  ? SyaqilTokens.colorPrimary
                  : SyaqilTokens.colorBorder,
            ),
            labelStyle: TextStyle(
              color: selected
                  ? SyaqilTokens.colorPrimaryDark
                  : SyaqilTokens.colorSlate,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 13,
            ),
            showCheckmark: false,
          );
        },
      ),
    );
  }
}
