import 'package:flutter/material.dart';
import 'package:laundryflow_mobile/sistem/komponen_umum.dart';
import 'package:laundryflow_mobile/sistem/tema_aplikasi.dart';
import 'package:laundryflow_mobile/ubah_disini/layar_buat_order.dart';
import 'package:laundryflow_mobile/ubah_disini/layar_detail_nota.dart';
import 'package:laundryflow_mobile/ubah_disini/logika_aplikasi.dart';
import 'package:laundryflow_mobile/ubah_disini/model_data.dart';

/// Layar 2: Beranda Antrean Cucian, Pencarian & Filter Status.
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
      MaterialPageRoute<LaundryOrder>(
        builder: (_) => CreateOrderView(viewModel: widget.viewModel),
      ),
    );
    if (created != null && mounted) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) =>
              OrderDetailView(orderId: created.id, viewModel: widget.viewModel),
        ),
      );
    }
  }

  void _openDetail(LaundryOrder order) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            OrderDetailView(orderId: order.id, viewModel: widget.viewModel),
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
            _buildHeader(vm),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: SyaqilTokens.maxContentWidth,
                  ),
                  child: Column(
                    children: [
                      // Pencarian nama pelanggan atau kode nota (LC-02)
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
                      _buildFilterBar(vm),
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

  // Header & Tombol Logout + Order Baru (tambah dialog konfirmasi logout di sini untuk LC-04)
  Widget _buildHeader(OrdersViewModel vm) {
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
                      '${widget.user.role.label}: ${widget.user.fullName}',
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
                  onPressed: widget.onLogout,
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
                      '${vm.activeCount} order perlu diproses',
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
                onPressed: _openCreateOrder,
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

  // Filter status antrean & penghitung (LC-03 / LC-08)
  Widget _buildFilterBar(OrdersViewModel vm) {
    final counts = {
      QueueFilter.semua: vm.activeCount,
      QueueFilter.proses: vm.processCount,
      QueueFilter.siap: vm.readyCount,
      QueueFilter.belumLunas: vm.unpaidActiveCount,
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
          final selected = vm.queueFilter == filter;
          final count = counts[filter] ?? 0;
          return ChoiceChip(
            selected: selected,
            onSelected: (_) => vm.setQueueFilter(filter),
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

    // Empty state saat hasil pencarian atau filter kosong (LC-05)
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
            itemBuilder: (_, index) => OrderSummaryCard(
              order: list[index],
              onTap: () => _openDetail(list[index]),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, index) => OrderSummaryCard(
            order: list[index],
            onTap: () => _openDetail(list[index]),
          ),
        );
      },
    );
  }
}
