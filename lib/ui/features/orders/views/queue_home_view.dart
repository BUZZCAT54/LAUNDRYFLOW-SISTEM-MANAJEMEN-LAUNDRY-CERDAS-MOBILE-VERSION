import 'package:flutter/material.dart';
import 'package:laundryflow_mobile/domain/models/app_user.dart';
import 'package:laundryflow_mobile/domain/models/laundry_order.dart';
import 'package:laundryflow_mobile/ui/core/formatters.dart';
import 'package:laundryflow_mobile/ui/core/status_badge.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_header.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_tokens.dart';
import 'package:laundryflow_mobile/ui/features/orders/view_models/orders_view_model.dart';
import 'package:laundryflow_mobile/ui/features/orders/views/create_order_view.dart';
import 'package:laundryflow_mobile/ui/features/orders/views/order_detail_view.dart';

/// Layar 2: Beranda Antrean Cucian & Pencarian Nota.
class QueueHomeView extends StatefulWidget {
  const QueueHomeView({
    super.key,
    required this.user,
    required this.viewModel,
    required this.onLogout,
  });

  final AppUser user;
  final OrdersViewModel viewModel;
  final VoidCallback onLogout;

  @override
  State<QueueHomeView> createState() => _QueueHomeViewState();
}

class _QueueHomeViewState extends State<QueueHomeView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreateOrder() async {
    final created = await Navigator.of(context).push<LaundryOrder>(
      MaterialPageRoute(
        builder: (_) => CreateOrderView(viewModel: widget.viewModel),
      ),
    );
    if (created != null && mounted) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => OrderDetailView(
            orderId: created.id,
            viewModel: widget.viewModel,
          ),
        ),
      );
    }
  }

  void _openDetail(LaundryOrder order) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => OrderDetailView(
          orderId: order.id,
          viewModel: widget.viewModel,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return Column(
          children: [
            _QueueHeader(
              user: widget.user,
              activeCount: vm.activeCount,
              onCreateOrder: _openCreateOrder,
              onLogout: widget.onLogout,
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
                        child: TextField(
                          key: const Key('queue_search_field'),
                          controller: _searchController,
                          onChanged: vm.setSearchQuery,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: SyaqilTokens.colorWhite,
                            prefixIcon: const Icon(Icons.search, size: 20),
                            hintText: 'Cari nama pelanggan atau kode nota...',
                            suffixIcon: vm.searchQuery.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      vm.setSearchQuery('');
                                    },
                                    icon: const Icon(Icons.close, size: 18),
                                  )
                                : null,
                          ),
                        ),
                      ),
                      _FilterBar(viewModel: vm),
                      const SizedBox(height: 6),
                      Expanded(child: _buildBody(vm)),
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

  Widget _buildBody(OrdersViewModel vm) {
    if (vm.isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 14),
              Text(
                'Memuat data antrean order...',
                style: TextStyle(
                  color: SyaqilTokens.colorInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Sinkronisasi daftar nota dan status cucian Syaqil Laundry.',
                textAlign: TextAlign.center,
                style: TextStyle(color: SyaqilTokens.colorSlate, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    if (vm.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 40,
                color: SyaqilTokens.colorDanger,
              ),
              const SizedBox(height: 10),
              const Text(
                'Gagal memuat daftar order',
                style: TextStyle(
                  color: SyaqilTokens.colorInk,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                vm.errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: SyaqilTokens.colorSlate),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: vm.loadAll,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final list = vm.filteredActiveOrders;
    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: SyaqilTokens.colorPrimarySoft,
                child: Icon(
                  Icons.local_laundry_service_outlined,
                  size: 28,
                  color: SyaqilTokens.colorPrimary,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Belum ada order pada filter ini',
                style: TextStyle(
                  color: SyaqilTokens.colorInk,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Semua cucian selesai atau belum ada data baru yang cocok.',
                textAlign: TextAlign.center,
                style: TextStyle(color: SyaqilTokens.colorSlate, fontSize: 13),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _openCreateOrder,
                icon: const Icon(Icons.add),
                label: const Text('Buat Order Baru'),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final useGrid =
            constraints.maxWidth > SyaqilTokens.largeScreenBreakpoint;
        if (useGrid) {
          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 430,
              mainAxisExtent: 126,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: list.length,
            itemBuilder: (_, index) => _OrderCard(
              order: list[index],
              onTap: () => _openDetail(list[index]),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, index) => _OrderCard(
            order: list[index],
            onTap: () => _openDetail(list[index]),
          ),
        );
      },
    );
  }
}

class _QueueHeader extends StatelessWidget {
  const _QueueHeader({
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

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.viewModel});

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

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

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
