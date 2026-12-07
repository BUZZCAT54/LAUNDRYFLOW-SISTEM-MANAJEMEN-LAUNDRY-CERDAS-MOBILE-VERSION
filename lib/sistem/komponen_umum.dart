import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:laundryflow_mobile/sistem/tema_aplikasi.dart';
import 'package:laundryflow_mobile/ubah_disini/layar_beranda.dart';
import 'package:laundryflow_mobile/ubah_disini/layar_laporan_tarif.dart';
import 'package:laundryflow_mobile/ubah_disini/layar_riwayat.dart';
import 'package:laundryflow_mobile/ubah_disini/logika_aplikasi.dart';
import 'package:laundryflow_mobile/ubah_disini/model_data.dart';

/// Header biru Syaqil Laundry dengan ikon status bar terang untuk edge-to-edge Android.
class SyaqilBlueHeader extends StatelessWidget {
  const SyaqilBlueHeader({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        width: double.infinity,
        color: SyaqilTokens.colorPrimary,
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: SyaqilTokens.maxContentWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lencana status ringkas yang konsisten di layar antrean, nota, dan riwayat.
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

/// Kerangka navigasi responsif: Bottom Navigation Bar di ponsel, NavigationRail di tablet.
class ResponsiveHomeShell extends StatefulWidget {
  const ResponsiveHomeShell({
    super.key,
    required this.user,
    required this.ordersViewModel,
    required this.onLogout,
  });

  final AppUser user;
  final OrdersViewModel ordersViewModel;
  final VoidCallback onLogout;

  @override
  State<ResponsiveHomeShell> createState() => _ResponsiveHomeShellState();
}

class _ResponsiveHomeShellState extends State<ResponsiveHomeShell> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.ordersViewModel.loadAll();
  }

  @override
  void didUpdateWidget(covariant ResponsiveHomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.user.isOwner && _selectedIndex > 1) {
      _selectedIndex = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <NavigationDestination>[
      const NavigationDestination(
        icon: Icon(Icons.receipt_long_outlined),
        selectedIcon: Icon(Icons.receipt_long),
        label: 'Order',
      ),
      const NavigationDestination(
        icon: Icon(Icons.history_outlined),
        selectedIcon: Icon(Icons.history),
        label: 'Riwayat',
      ),
      if (widget.user.isOwner)
        const NavigationDestination(
          icon: Icon(Icons.bar_chart_outlined),
          selectedIcon: Icon(Icons.bar_chart),
          label: 'Laporan',
        ),
    ];

    final pages = <Widget>[
      QueueHomeView(
        user: widget.user,
        viewModel: widget.ordersViewModel,
        onLogout: widget.onLogout,
      ),
      HistoryView(user: widget.user, viewModel: widget.ordersViewModel),
      if (widget.user.isOwner)
        OwnerReportView(user: widget.user, viewModel: widget.ordersViewModel),
    ];

    final safeIndex = _selectedIndex.clamp(0, pages.length - 1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet =
            constraints.maxWidth > SyaqilTokens.largeScreenBreakpoint;

        if (isTablet) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: safeIndex,
                  onDestinationSelected: (index) {
                    setState(() => _selectedIndex = index);
                  },
                  backgroundColor: SyaqilTokens.colorWhite,
                  indicatorColor: SyaqilTokens.colorPrimarySoft,
                  labelType: NavigationRailLabelType.all,
                  selectedIconTheme: const IconThemeData(
                    color: SyaqilTokens.colorPrimary,
                  ),
                  selectedLabelTextStyle: const TextStyle(
                    color: SyaqilTokens.colorPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                  unselectedLabelTextStyle: const TextStyle(
                    color: SyaqilTokens.colorSlate,
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                  destinations: [
                    for (final dest in destinations)
                      NavigationRailDestination(
                        icon: dest.icon,
                        selectedIcon: dest.selectedIcon,
                        label: Text(dest.label),
                      ),
                  ],
                ),
                const VerticalDivider(
                  width: 1,
                  color: SyaqilTokens.colorBorder,
                ),
                Expanded(child: pages[safeIndex]),
              ],
            ),
          );
        }

        return Scaffold(
          body: pages[safeIndex],
          bottomNavigationBar: DecoratedBox(
            decoration: const BoxDecoration(
              color: SyaqilTokens.colorWhite,
              border: Border(top: BorderSide(color: SyaqilTokens.colorBorder)),
            ),
            child: NavigationBar(
              selectedIndex: safeIndex,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
              },
              backgroundColor: SyaqilTokens.colorWhite,
              indicatorColor: SyaqilTokens.colorPrimarySoft,
              destinations: destinations,
            ),
          ),
        );
      },
    );
  }
}
