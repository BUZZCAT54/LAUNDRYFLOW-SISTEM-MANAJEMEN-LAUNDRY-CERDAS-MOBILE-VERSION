import 'package:flutter/material.dart';

import '../../domain/models/app_user.dart';
import '../features/orders/view_models/orders_view_model.dart';
import '../features/orders/views/history_view.dart';
import '../features/orders/views/queue_home_view.dart';
import '../features/owner/views/owner_report_view.dart';
import 'syaqil_tokens.dart';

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
      HistoryView(
        user: widget.user,
        viewModel: widget.ordersViewModel,
      ),
      if (widget.user.isOwner)
        OwnerReportView(
          user: widget.user,
          viewModel: widget.ordersViewModel,
        ),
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
              border: Border(
                top: BorderSide(color: SyaqilTokens.colorBorder),
              ),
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
